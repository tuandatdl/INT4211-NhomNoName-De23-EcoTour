import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/tour_model.dart';
import '../models/booking_model.dart';
import 'notification_permission_service.dart';
import 'secure_token_storage.dart';

/// Lỗi riêng của tầng mạng (mất mạng, quá hạn chờ, lỗi kết nối HTTP).
/// Ném thông điệp tiếng Việt thân thiện thay vì để SocketException lọt ra giao diện.
class LoiMangException implements Exception {
  final String thongBao;
  const LoiMangException(this.thongBao);
  @override
  String toString() => thongBao;
}

/// Lỗi phiên đăng nhập hết hạn (HTTP 401) - màn hình bắt lỗi này để yêu cầu đăng nhập lại.
class PhienHetHanException implements Exception {
  final String thongBao;
  PhienHetHanException([
    this.thongBao = 'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại',
  ]);
  @override
  String toString() => thongBao;
}

/// Lỗi trả về từ máy chủ kèm mã HTTP và thông báo tiếng Việt.
class ApiException implements Exception {
  final int maLoi;
  final String thongBao;
  ApiException(this.maLoi, this.thongBao);
  @override
  String toString() => thongBao;
}

class ApiService {
  // Đổi máy chủ khi chạy thử mà không cần sửa code:
  //   flutter run -d chrome --dart-define=API_URL=http://localhost:3000
  //   flutter run -d emulator-5554 --dart-define=API_URL=http://10.0.2.2:3000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://ecotour-nhomnoname-api.onrender.com',
  );
  static const String logTag = 'NhomNoName_Log';

  // Render gói Free ngủ sau 15 phút, lần gọi đầu mất khoảng 1 phút để thức dậy
  static const Duration _timeout = Duration(seconds: 90);

  static Future<Map<String, String>> _headers() async {
    final token = await SecureTokenStorage.docToken();
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Giải mã body bằng utf8 để không lỗi font tiếng Việt.
  static dynamic _giaiMa(http.Response res) {
    if (res.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  /// Backend của nhóm có 2 kiểu trả lỗi: {loi: ...} (TV1) và {thongBao: ...} (TV2).
  static String _layThongBaoLoi(
    dynamic data,
    int maLoi, {
    String? macDinh,
  }) {
    if (data is Map) {
      final tb = data['loi'] ?? data['thongBao'];
      if (tb != null && tb.toString().trim().isNotEmpty) {
        return tb.toString();
      }
    }
    return macDinh ?? 'Lỗi máy chủ ($maLoi)';
  }

  /// Backend có route trả mảng thẳng, có route bọc trong {duLieu: [...]}.
  static List _layDanhSach(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['duLieu'] is List) return data['duLieu'] as List;
    return [];
  }

  /// Bọc mọi lời gọi HTTP để đặt hạn chờ và phân biệt rõ mất mạng / quá hạn / lỗi kết nối.
  static Future<http.Response> _goiMang(
    Future<http.Response> Function() thucThi,
  ) async {
    try {
      return await thucThi().timeout(_timeout);
    } on SocketException {
      throw const LoiMangException(
        'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc 4G.',
      );
    } on TimeoutException {
      throw const LoiMangException(
        'Máy chủ phản hồi quá chậm (Render có thể đang khởi động). Vui lòng thử lại sau.',
      );
    } on http.ClientException catch (e) {
      throw LoiMangException('Lỗi kết nối mạng: ${e.message}');
    }
  }

  /// Kiểm tra mã trạng thái, phân biệt rõ 401 / 403 / 404 / 5xx để màn hình xử lý đúng.
  static dynamic _xuLyPhanHoi(http.Response res) {
    final data = _giaiMa(res);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    if (res.statusCode == 401) {
      throw PhienHetHanException(_layThongBaoLoi(data, 401));
    }
    if (res.statusCode == 403) {
      throw ApiException(
        403,
        _layThongBaoLoi(
          data,
          403,
          macDinh: 'Bạn không có quyền thực hiện thao tác này (403).',
        ),
      );
    }
    if (res.statusCode == 404) {
      throw ApiException(
        404,
        _layThongBaoLoi(
          data,
          404,
          macDinh: 'Không tìm thấy dữ liệu yêu cầu (404).',
        ),
      );
    }
    if (res.statusCode >= 500) {
      throw ApiException(
        res.statusCode,
        _layThongBaoLoi(
          data,
          res.statusCode,
          macDinh:
              'Máy chủ đang gặp sự cố (${res.statusCode}). Vui lòng thử lại sau.',
        ),
      );
    }
    throw ApiException(res.statusCode, _layThongBaoLoi(data, res.statusCode));
  }

  // ---------------------------------------------------------------------------
  // 1. XÁC THỰC NGƯỜI DÙNG (POST /auth/dang-nhap, POST /auth/dang-ky)
  // ---------------------------------------------------------------------------
  static Future<Map<String, dynamic>> dangNhap(
    String email,
    String matKhau,
  ) async {
    final res = await _goiMang(
      () => http.post(
        Uri.parse('$baseUrl/auth/dang-nhap'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'matKhau': matKhau}),
      ),
    );

    final data = _xuLyPhanHoi(res);
    final token = (data is Map ? data['token']?.toString() : null) ?? '';
    await SecureTokenStorage.luuToken(token);

    if (data is Map && data['nguoiDung'] is Map) {
      await _luuThongTinNguoiDung(
        data['nguoiDung'] as Map,
        emailMacDinh: email,
      );
    }

    return {
      'thanhCong': true,
      'token': token,
      if (data is Map) ...Map<String, dynamic>.from(data),
    };
  }

  static Future<void> _luuThongTinNguoiDung(
    Map nd, {
    String? emailMacDinh,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'ho_ten',
      nd['hoTen']?.toString() ?? nd['ho_ten']?.toString() ?? '',
    );
    await prefs.setString(
      'email',
      nd['email']?.toString() ?? emailMacDinh ?? '',
    );
    await prefs.setString('sdt', nd['sdt']?.toString() ?? '');
    await prefs.setString(
      'vai_tro',
      nd['vaiTro']?.toString() ?? nd['vai_tro']?.toString() ?? 'KHACH',
    );
    final taoLuc = nd['taoLuc']?.toString() ?? nd['tao_luc']?.toString();
    if (taoLuc != null && taoLuc.isNotEmpty) {
      await prefs.setString('tao_luc', taoLuc);
    }
  }

  static Future<Map<String, dynamic>> dangKy({
    required String hoTen,
    required String email,
    required String matKhau,
    String? sdt,
  }) async {
    final res = await _goiMang(
      () => http.post(
        Uri.parse('$baseUrl/auth/dang-ky'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hoTen': hoTen,
          'email': email,
          'matKhau': matKhau,
          if (sdt != null && sdt.trim().isNotEmpty) 'sdt': sdt.trim(),
        }),
      ),
    );

    final data = _xuLyPhanHoi(res);
    return {
      'thanhCong': true,
      if (data is Map) ...Map<String, dynamic>.from(data),
    };
  }

  static Future<bool> daDangNhap() async {
    final token = await SecureTokenStorage.docToken();
    return token.isNotEmpty;
  }

  static Future<String> layTenNguoiDung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('ho_ten') ?? '';
  }

  static Future<String> layEmailNguoiDung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email') ?? '';
  }

  static Future<String> laySdtNguoiDung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sdt') ?? '';
  }

  static Future<String> layVaiTroNguoiDung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('vai_tro') ?? 'KHACH';
  }

  static Future<String> layNgayThamGiaNguoiDung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('tao_luc') ?? '';
  }

  /// Đồng bộ lại hồ sơ người dùng đang đăng nhập từ GET /auth/toi.
  static Future<Map<String, dynamic>?> dongBoThongTinToi() async {
    final loggedIn = await daDangNhap();
    if (!loggedIn) return null;

    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/auth/toi'), headers: headers),
    );
    final data = _xuLyPhanHoi(res);
    if (data is Map) {
      await _luuThongTinNguoiDung(data);
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  /// PUT /auth/toi - Cập nhật họ tên, email, số điện thoại người dùng.
  static Future<Map<String, dynamic>> capNhatThongTinCaNhan({
    required String hoTen,
    required String email,
    String? sdt,
  }) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.put(
        Uri.parse('$baseUrl/auth/toi'),
        headers: headers,
        body: jsonEncode({
          'hoTen': hoTen.trim(),
          'email': email.trim(),
          'sdt': (sdt ?? '').trim(),
        }),
      ),
    );
    if (res.statusCode == 404) {
      throw ApiException(
        404,
        'Máy chủ chưa cập nhật API sửa thông tin cá nhân (PUT /auth/toi).',
      );
    }
    final data = _xuLyPhanHoi(res);
    if (data is Map && data['nguoiDung'] is Map) {
      await _luuThongTinNguoiDung(data['nguoiDung'] as Map);
    } else if (data is Map) {
      await _luuThongTinNguoiDung(data);
    }
    return Map<String, dynamic>.from(data as Map);
  }

  /// PATCH /auth/doi-mat-khau - Đổi mật khẩu tài khoản hiện tại.
  static Future<Map<String, dynamic>> doiMatKhau({
    required String matKhauCu,
    required String matKhauMoi,
  }) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.patch(
        Uri.parse('$baseUrl/auth/doi-mat-khau'),
        headers: headers,
        body: jsonEncode({
          'matKhauCu': matKhauCu,
          'matKhauMoi': matKhauMoi,
        }),
      ),
    );
    if (res.statusCode == 404) {
      throw ApiException(
        404,
        'Máy chủ chưa cập nhật API đổi mật khẩu (PATCH /auth/doi-mat-khau).',
      );
    }
    final data = _xuLyPhanHoi(res);
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<void> dangXuat() async {
    await SecureTokenStorage.xoaToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ho_ten');
    await prefs.remove('email');
    await prefs.remove('sdt');
    await prefs.remove('vai_tro');
    await prefs.remove('tao_luc');
  }

  // ---------------------------------------------------------------------------
  // 2. KHÁM PHÁ & LỌC TOUR DU LỊCH SINH THÁI (GET /tour, GET /tour/:id/lich-trinh)
  // ---------------------------------------------------------------------------
  static Future<List<TourModel>> layDanhSachTour({
    String? diemDen,
    String? khuVuc,
    int? soNgay,
    int? giaMin,
    int? giaMax,
    String? tuKhoa,
    String? sapXep,
  }) async {
    final queryParams = <String, String>{};
    if (soNgay != null && soNgay > 0) {
      queryParams['so_ngay'] = soNgay.toString();
    }
    if (giaMax != null && giaMax > 0) {
      queryParams['gia_max'] = giaMax.toString();
    }
    final tk = (tuKhoa ?? diemDen ?? '').trim();
    if (tk.isNotEmpty) {
      queryParams['tu_khoa'] = tk;
    }

    final uri = Uri.parse('$baseUrl/tour')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final headers = await _headers();
    final res = await _goiMang(() => http.get(uri, headers: headers));
    final data = _xuLyPhanHoi(res);
    var ds = _layDanhSach(data)
        .map((e) => TourModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // Lọc bổ sung phía client theo khu vực, khoảng giá và từ khóa để phản hồi chính xác
    final kv = (khuVuc ?? '').trim();
    if (kv.isNotEmpty && kv != 'TAT_CA') {
      ds = ds.where((t) => t.khuVuc == kv).toList();
    }
    if (soNgay != null && soNgay > 0) {
      ds = ds.where((t) => t.soNgay == soNgay).toList();
    }
    if (giaMin != null && giaMin > 0) {
      ds = ds.where((t) => t.giaNguoiLon >= giaMin).toList();
    }
    if (giaMax != null && giaMax > 0) {
      ds = ds.where((t) => t.giaNguoiLon <= giaMax).toList();
    }
    if (tk.isNotEmpty) {
      final q = tk.toLowerCase();
      ds = ds
          .where(
            (t) =>
                t.ten.toLowerCase().contains(q) ||
                t.moTa.toLowerCase().contains(q) ||
                t.khuVuc.toLowerCase().contains(q),
          )
          .toList();
    }

    // Sắp xếp danh sách tour theo lựa chọn của người dùng
    switch (sapXep) {
      case 'GIA_TANG':
        ds.sort((a, b) => a.giaNguoiLon.compareTo(b.giaNguoiLon));
        break;
      case 'GIA_GIAM':
        ds.sort((a, b) => b.giaNguoiLon.compareTo(a.giaNguoiLon));
        break;
      case 'SAO_CAO':
        ds.sort((a, b) => b.danhGiaSao.compareTo(a.danhGiaSao));
        break;
      case 'NGAY_DAI':
        ds.sort((a, b) => b.soNgay.compareTo(a.soNgay));
        break;
      default:
        ds.sort((a, b) => a.id.compareTo(b.id));
    }

    return ds;
  }

  // GET /tour/:id - Chi tiết một tour công khai
  static Future<TourModel> layChiTietTour(int tourId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/tour/$tourId'), headers: headers),
    );
    final data = _xuLyPhanHoi(res);
    return TourModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  // GET /tour/:id/lich-trinh - Lịch trình chi tiết theo giờ và điểm đến của Tour
  static Future<List<LichTrinhModel>> layLichTrinhTour(int tourId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(
        Uri.parse('$baseUrl/tour/$tourId/lich-trinh'),
        headers: headers,
      ),
    );
    final data = _xuLyPhanHoi(res);
    return _layDanhSach(data)
        .map(
          (e) => LichTrinhModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  // GET /tour/:id/danh-gia - Danh sách đánh giá của khách đã trải nghiệm Tour
  static Future<DanhGiaTourTongHopModel?> layDanhGiaTour(int tourId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(
        Uri.parse('$baseUrl/tour/$tourId/danh-gia'),
        headers: headers,
      ),
    );
    if (res.statusCode == 404) {
      // Hỗ trợ an toàn nếu server chưa cập nhật endpoint /tour/:id/danh-gia
      return null;
    }
    final data = _xuLyPhanHoi(res);
    if (data is Map) {
      return DanhGiaTourTongHopModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // 3. SUẤT KHỞI HÀNH, ĐẶT CHỖ, VÉ QR & HỦY ĐƠN
  // ---------------------------------------------------------------------------
  // GET /tour/:id/suat - Danh sách suất kèm số chỗ còn lại (máy chủ tính)
  static Future<List<SuatModel>> layDanhSachSuat(int tourId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/tour/$tourId/suat'), headers: headers),
    );
    final data = _xuLyPhanHoi(res);
    return _layDanhSach(data).map((e) => SuatModel.fromJson(e)).toList();
  }

  // GET /danh-muc/dich-vu-kem - Danh sách dịch vụ kèm theo (API của TV2)
  static Future<List<DichVuKemModel>> layDanhSachDichVuKem() async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(
        Uri.parse('$baseUrl/danh-muc/dich-vu-kem'),
        headers: headers,
      ),
    );
    final data = _xuLyPhanHoi(res);
    return _layDanhSach(data).map((e) => DichVuKemModel.fromJson(e)).toList();
  }

  // GET /khuyen-mai - Danh sách mã khuyến mãi đang còn hiệu lực từ CSDL
  static Future<List<KhuyenMaiModel>> layDanhSachKhuyenMai() async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/khuyen-mai'), headers: headers),
    );
    if (res.statusCode == 404) {
      // Dự phòng nếu backend chưa cập nhật endpoint /khuyen-mai
      return List<KhuyenMaiModel>.from(dsKhuyenMaiEcoTour);
    }
    final data = _xuLyPhanHoi(res);
    return _layDanhSach(data)
        .map((e) => KhuyenMaiModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // POST /khuyen-mai/kiem-tra - Kiểm tra mã nhập tay trực tiếp với máy chủ
  static Future<KhuyenMaiModel> kiemTraMaKhuyenMai({
    required String maKhuyenMai,
    required int tongGoc,
    required int tongKhach,
  }) async {
    final code = maKhuyenMai.trim().toUpperCase();
    final headers = await _headers();
    final res = await _goiMang(
      () => http.post(
        Uri.parse('$baseUrl/khuyen-mai/kiem-tra'),
        headers: headers,
        body: jsonEncode({
          'maKhuyenMai': code,
          'tongGoc': tongGoc,
          'tongKhach': tongKhach,
        }),
      ),
    );
    if (res.statusCode == 404) {
      final localKm = timKhuyenMaiTheoMa(code);
      if (localKm == null) {
        throw ApiException(400, 'Mã khuyến mãi "$code" không hợp lệ.');
      }
      final loi = localKm.kiemTraDieuKien(
        tongGoc: tongGoc,
        tongKhach: tongKhach,
      );
      if (loi != null) throw ApiException(400, loi);
      return localKm;
    }
    final data = _xuLyPhanHoi(res);
    final raw = data is Map && data['duLieu'] is Map
        ? Map<String, dynamic>.from(data['duLieu'] as Map)
        : Map<String, dynamic>.from(data as Map);
    return KhuyenMaiModel.fromJson(raw);
  }

  // POST /dat-cho - Máy chủ kiểm tra và trừ chỗ trong 1 transaction có FOR UPDATE.
  static Future<Map<String, dynamic>> taoDatCho({
    required int suatId,
    required List<HanhKhachModel> dsHanhKhach,
    required List<DichVuKemModel> dsDichVu,
    String? maKhuyenMai,
  }) async {
    final codeKm = (maKhuyenMai ?? '').trim().toUpperCase();
    final body = {
      'suatId': suatId,
      'dsHanhKhach': dsHanhKhach.map((hk) => hk.toJson()).toList(),
      'dsDichVu': dsDichVu
          .where((dv) => dv.soLuong > 0)
          .map((dv) => dv.toDatDichVuJson())
          .toList(),
      if (codeKm.isNotEmpty) 'maKhuyenMai': codeKm,
    };

    final headers = await _headers();
    final res = await _goiMang(
      () => http.post(
        Uri.parse('$baseUrl/dat-cho'),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    final data = _xuLyPhanHoi(res);
    return Map<String, dynamic>.from(data as Map);
  }

  // GET /dat-cho/cua-toi - Danh sách đơn của khách đang đăng nhập
  static Future<List<DatChoItemModel>> layDonDatChoCuaToi() async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/dat-cho/cua-toi'), headers: headers),
    );
    final data = _xuLyPhanHoi(res);
    return _layDanhSach(data).map((e) => DatChoItemModel.fromJson(e)).toList();
  }

  // GET /dat-cho/:id/ve - Chi tiết vé, hành khách, dịch vụ kèm, trạng thái điểm danh
  static Future<VeChiTietModel> layChiTietVe(int datChoId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(
        Uri.parse('$baseUrl/dat-cho/$datChoId/ve'),
        headers: headers,
      ),
    );
    final data = _xuLyPhanHoi(res);
    return VeChiTietModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  // PATCH /dat-cho/:id/huy - Máy chủ tự tính tiền hoàn theo bảng chinh_sach_huy
  static Future<Map<String, dynamic>> huyDatCho(int datChoId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.patch(
        Uri.parse('$baseUrl/dat-cho/$datChoId/huy'),
        headers: headers,
      ),
    );
    final data = _xuLyPhanHoi(res);
    return Map<String, dynamic>.from(data as Map);
  }

  // POST /danh-gia - Gửi đánh giá sao cho tour và hướng dẫn viên
  static Future<Map<String, dynamic>> guiDanhGia({
    required int datChoId,
    required int soSaoTour,
    required int soSaoHdv,
    String? noiDung,
  }) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.post(
        Uri.parse('$baseUrl/danh-gia'),
        headers: headers,
        body: jsonEncode({
          'datChoId': datChoId,
          'soSaoTour': soSaoTour,
          'soSaoHdv': soSaoHdv,
          if (noiDung != null && noiDung.trim().isNotEmpty)
            'noiDung': noiDung.trim(),
        }),
      ),
    );
    final data = _xuLyPhanHoi(res);
    return Map<String, dynamic>.from(data as Map);
  }

  // ---------------------------------------------------------------------------
  // 4. THÔNG BÁO CẬP NHẬT CHUYẾN ĐI (GET /thong-bao, PATCH /thong-bao/...)
  // ---------------------------------------------------------------------------
  static Future<DanhSachThongBaoModel> layDanhSachThongBao() async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.get(Uri.parse('$baseUrl/thong-bao'), headers: headers),
    );
    if (res.statusCode == 404) {
      // Dự phòng nếu máy chủ chưa triển khai /thong-bao: tự tổng hợp từ danh sách đơn
      final dsDon = await layDonDatChoCuaToi();
      final ds = dsDon.map(_taoThongBaoDuPhongTuDon).toList();
      return DanhSachThongBaoModel(
        duLieu: ds,
        soChuaDoc: ds.where((e) => !e.daDoc).length,
        dangDungDuPhong: true,
      );
    }
    final data = _xuLyPhanHoi(res);
    final ds = _layDanhSach(data)
        .map((e) => ThongBaoModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    NotificationPermissionService.dongBoThongBaoRaHeThong(ds);
    final soChuaDoc = data is Map && data['soChuaDoc'] != null
        ? soNguyen(data['soChuaDoc'])
        : ds.where((e) => !e.daDoc).length;
    return DanhSachThongBaoModel(duLieu: ds, soChuaDoc: soChuaDoc);
  }

  static Future<int> laySoThongBaoChuaDoc() async {
    final loggedIn = await daDangNhap();
    if (!loggedIn) return 0;
    try {
      final kq = await layDanhSachThongBao();
      return kq.soChuaDoc;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> danhDauDaDocThongBao(int thongBaoId) async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.patch(
        Uri.parse('$baseUrl/thong-bao/$thongBaoId/da-doc'),
        headers: headers,
      ),
    );
    if (res.statusCode == 404) return;
    _xuLyPhanHoi(res);
  }

  static Future<void> danhDauDocTatCaThongBao() async {
    final headers = await _headers();
    final res = await _goiMang(
      () => http.patch(
        Uri.parse('$baseUrl/thong-bao/doc-tat-ca'),
        headers: headers,
      ),
    );
    if (res.statusCode == 404) return;
    _xuLyPhanHoi(res);
  }

  static ThongBaoModel _taoThongBaoDuPhongTuDon(DatChoItemModel don) {
    final ngay = ngayHienThi(don.ngayDi);
    late String loai;
    late String tieuDe;
    late String noiDung;

    if (don.daHuy) {
      loai = 'DA_HUY';
      tieuDe = 'Chuyến đi đã bị hủy';
      noiDung = don.tienHoan > 0
          ? 'Đơn ${don.maVe} (${don.tenTour}, đi $ngay) đã hủy. Số tiền hoàn: ${don.tienHoan}đ.'
          : 'Đơn ${don.maVe} (${don.tenTour}, đi $ngay) đã chuyển sang trạng thái hủy.';
    } else if (don.daHoanTat) {
      loai = 'HOAN_TAT';
      tieuDe = 'Chuyến đi đã hoàn tất';
      noiDung =
          'Đơn ${don.maVe} (${don.tenTour}, đi $ngay) đã hoàn tất. Bạn có thể gửi đánh giá cho tour và HDV.';
    } else if (don.suatDangKhoiHanh) {
      loai = 'KHOI_HANH';
      tieuDe = 'Chuyến đi đang khởi hành';
      noiDung =
          'Chuyến ${don.tenTour} (${don.maVe}, đi $ngay lúc ${don.gioTapTrung}) đang khởi hành.';
    } else if (don.daCheckIn) {
      loai = 'DA_CHECKIN';
      tieuDe = 'Đã điểm danh lên xe/tàu';
      noiDung =
          'Đoàn vé ${don.maVe} (${don.tenTour}) đã điểm danh thành công tại điểm đón.';
    } else {
      loai = 'DAT_CHO';
      tieuDe = 'Đặt tour thành công';
      noiDung =
          'Mã vé ${don.maVe} – ${don.tenTour}, khởi hành $ngay lúc ${don.gioTapTrung}.';
    }

    return ThongBaoModel(
      id: don.id,
      datChoId: don.id,
      tourId: don.tourId,
      loai: loai,
      tieuDe: tieuDe,
      noiDung: noiDung,
      daDoc: true,
      taoLuc: don.datLuc,
      maVe: don.maVe,
      tenTour: don.tenTour,
      ngayDi: don.ngayDi,
      gioTapTrung: don.gioTapTrung,
      diemTapTrung: don.diemTapTrung,
      trangThaiDon: don.trangThai,
      trangThaiSuat: don.trangThaiSuat,
      tongTien: don.tongTien,
      tienHoan: don.tienHoan,
      daDanhGia: don.daDanhGia,
    );
  }
}
