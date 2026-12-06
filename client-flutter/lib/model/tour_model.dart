import '../models/booking_model.dart';

/// Ảnh dự phòng sinh thái biển đảo / rừng ngập mặn đã xác minh HTTP 200.
const String anhSinhThaiDuPhong =
    'https://images.unsplash.com/photo-1528046652967-217fde4a4529?auto=format&fit=crop&w=900&q=80';

/// Mô hình dữ liệu Tour du lịch sinh thái Cần Giờ - Vũng Tàu (Đề 23 - NhomNoName).
/// Xử lý an toàn các cột NUMERIC/AVG của PostgreSQL trả về dưới dạng chuỗi ("550000.00", "5.0").
class TourModel {
  final int id;
  final String ten;
  final String moTa;
  final int soNgay;
  final int giaNguoiLon;
  final int giaTreEm;
  final String anhUrl;
  final String trangThai;
  final double danhGiaSao;
  final int soLuotDanhGia;
  final List<String> cacPhuongTien;
  final List<String> cacDiemDon;

  TourModel({
    required this.id,
    required this.ten,
    required this.moTa,
    required this.soNgay,
    required this.giaNguoiLon,
    required this.giaTreEm,
    required this.anhUrl,
    required this.trangThai,
    this.danhGiaSao = 5.0,
    this.soLuotDanhGia = 0,
    this.cacPhuongTien = const [],
    this.cacDiemDon = const [],
  });

  /// Phân loại khu vực tự động từ tên và mô tả tour phục vụ bộ lọc đa tiêu chí:
  /// - 'Liên tuyến': đi qua cả Cần Giờ và Vũng Tàu (hoặc có chữ Liên tuyến)
  /// - 'Vũng Tàu': các điểm sinh thái tại Vũng Tàu (Hồ Mây, Núi Dinh, Nghinh Phong, Hải Đăng, Núi Nhỏ)
  /// - 'Cần Giờ': các điểm rừng ngập mặn Cần Giờ (Rừng Sác, Đảo Khỉ, Cần Thạnh, Vàm Sát)
  String get khuVuc {
    final gop = '${ten.toLowerCase()} ${moTa.toLowerCase()}';
    final coCanGio =
        gop.contains('cần giờ') ||
        gop.contains('rừng sác') ||
        gop.contains('đảo khỉ') ||
        gop.contains('cần thạnh') ||
        gop.contains('vàm sát') ||
        gop.contains('thiềng liềng');
    final coVungTau =
        gop.contains('vũng tàu') ||
        gop.contains('hồ mây') ||
        gop.contains('núi dinh') ||
        gop.contains('nghinh phong') ||
        gop.contains('núi nhỏ') ||
        gop.contains('bạch dinh') ||
        gop.contains('hải đăng');
    if (gop.contains('liên tuyến') || (coCanGio && coVungTau)) {
      return 'Liên tuyến';
    }
    if (coVungTau) return 'Vũng Tàu';
    return 'Cần Giờ';
  }

  /// Nhãn thời lượng dễ đọc trên thẻ Tour ("1 Ngày" hoặc "2 Ngày 1 Đêm").
  String get nhanThoiLuong =>
      soNgay <= 1 ? '1 Ngày' : '$soNgay Ngày ${soNgay - 1} Đêm';

  factory TourModel.fromJson(Map<String, dynamic> json) {
    final rawSao = json['danh_gia_sao'];
    final sao = rawSao is num
        ? rawSao.toDouble()
        : (double.tryParse(rawSao?.toString() ?? '') ?? 5.0);

    final rawAnh = json['anh_url']?.toString().trim() ?? '';
    final anhHopLe =
        rawAnh.isNotEmpty &&
            !rawAnh.contains('photo-1511497584788-87676104235f')
        ? rawAnh
        : anhSinhThaiDuPhong;

    return TourModel(
      id: soNguyen(json['id']),
      ten: json['ten']?.toString() ?? '',
      moTa: json['mo_ta']?.toString() ?? '',
      soNgay: soNguyen(json['so_ngay'], 1),
      giaNguoiLon: soNguyen(json['gia_nguoi_lon']),
      giaTreEm: soNguyen(json['gia_tre_em']),
      anhUrl: anhHopLe,
      trangThai: json['trang_thai']?.toString() ?? 'HOAT_DONG',
      danhGiaSao: sao,
      soLuotDanhGia: soNguyen(json['so_luot_danh_gia']),
      cacPhuongTien: (json['cac_phuong_tien'] as List? ?? [])
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList(),
      cacDiemDon: (json['cac_diem_don'] as List? ?? [])
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList(),
    );
  }
}

/// Mô hình một mốc lịch trình theo giờ của Tour (GET /tour/:id/lich-trinh).
class LichTrinhModel {
  final int id;
  final int tourId;
  final int ngayThu;
  final int thuTu;
  final String gio;
  final String hoatDong;
  final int? diemDenId;
  final String? tenDiemDen;
  final String? khuVucDiemDen;
  final String? anhDiemDen;
  final double? viDo;
  final double? kinhDo;

  LichTrinhModel({
    required this.id,
    required this.tourId,
    required this.ngayThu,
    required this.thuTu,
    required this.gio,
    required this.hoatDong,
    this.diemDenId,
    this.tenDiemDen,
    this.khuVucDiemDen,
    this.anhDiemDen,
    this.viDo,
    this.kinhDo,
  });

  factory LichTrinhModel.fromJson(Map<String, dynamic> json) {
    return LichTrinhModel(
      id: soNguyen(json['id']),
      tourId: soNguyen(json['tour_id']),
      ngayThu: soNguyen(json['ngay_thu'], 1),
      thuTu: soNguyen(json['thu_tu'], 1),
      gio: json['gio']?.toString() ?? '',
      hoatDong: json['hoat_dong']?.toString() ?? '',
      diemDenId: json['diem_den_id'] != null
          ? soNguyen(json['diem_den_id'])
          : null,
      tenDiemDen: json['ten_diem_den']?.toString(),
      khuVucDiemDen: json['khu_vuc_diem_den']?.toString(),
      anhDiemDen: json['anh_diem_den']?.toString(),
      viDo: double.tryParse(json['vi_do']?.toString() ?? ''),
      kinhDo: double.tryParse(json['kinh_do']?.toString() ?? ''),
    );
  }
}

/// Thông tin mở rộng về chuyến đi (Điểm tham quan, Ẩm thực, Phương tiện, Thời gian lý tưởng...).
class ThongTinChuyenDiModel {
  final String diemThamQuan;
  final String amThuc;
  final String phuongTien;
  final String thoiGianLyTuong;
  final String diemTapTrung;
  final String baoGomVaLuuY;

  const ThongTinChuyenDiModel({
    required this.diemThamQuan,
    required this.amThuc,
    required this.phuongTien,
    required this.thoiGianLyTuong,
    required this.diemTapTrung,
    required this.baoGomVaLuuY,
  });

  factory ThongTinChuyenDiModel.tongHop({
    required TourModel tour,
    required List<LichTrinhModel> dsLichTrinh,
    required List<SuatModel> dsSuat,
  }) {
    final gop = '${tour.ten.toLowerCase()} ${tour.moTa.toLowerCase()}';

    // 1. Điểm tham quan rút từ lịch trình API (loại trùng)
    final dsDiemDen = dsLichTrinh
        .map((e) => e.tenDiemDen?.trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    final diemThamQuan = dsDiemDen.isNotEmpty
        ? dsDiemDen.join(' • ')
        : (tour.khuVuc == 'Vũng Tàu'
              ? 'Ngọn Hải Đăng, Bạch Dinh, Mũi Nghinh Phong, Hồ Mây'
              : (tour.khuVuc == 'Liên tuyến'
                    ? 'Rừng ngập mặn Cần Giờ, Đảo Khỉ, Phà biển Gành Rái & Biển Vũng Tàu'
                    : 'Khu dự trữ sinh quyển Cần Giờ, Đảo Khỉ, Chiến khu Rừng Sác'));

    // 2. Phương tiện & điểm đón rút từ suất khởi hành thật
    final dsPhuongTien = {
      ...tour.cacPhuongTien,
      ...dsSuat.map((s) => s.phuongTien.trim()).where((e) => e.isNotEmpty),
    }.toList();
    final phuongTien = dsPhuongTien.isNotEmpty
        ? dsPhuongTien.join(' / ')
        : (gop.contains('tàu cao tốc')
              ? 'Tàu cao tốc sinh thái & Xe du lịch máy lạnh'
              : (tour.khuVuc == 'Liên tuyến'
                    ? 'Xe du lịch sinh thái, Ca nô & Phà biển Vịnh Gành Rái'
                    : 'Xe du lịch sinh thái máy lạnh đời mới'));

    final dsDiemDon = {
      ...tour.cacDiemDon,
      ...dsSuat.map((s) => s.diemTapTrung.trim()).where((e) => e.isNotEmpty),
    }.toList();
    final diemTapTrung = dsDiemDon.isNotEmpty
        ? dsDiemDon.join(' | ')
        : 'Đón tại điểm hẹn trung tâm TP.HCM (xem chi tiết từng suất)';

    // 3. Ẩm thực đặc trưng theo tuyến
    String amThuc;
    if (gop.contains('cắm trại') || gop.contains('bbq')) {
      amThuc = 'Tiệc nướng BBQ hải sản bãi biển Cần Giờ, lẩu cá dứa & bữa sáng nóng hổi.';
    } else if (gop.contains('nông trại') || gop.contains('trái cây')) {
      amThuc = 'Thực đơn farm-to-table hữu cơ, trái cây tươi hái tại vườn & suối khoáng.';
    } else if (gop.contains('đom đóm')) {
      amThuc = 'Bữa tối sông nước trên thuyền gỗ: cháo hàu Cần Giờ & tôm đất hấp dừa.';
    } else if (tour.khuVuc == 'Liên tuyến') {
      amThuc = 'Trọn vị 2 miền: Lẩu cá dứa Cần Giờ, bánh khọt & hải sản tươi phố biển Vũng Tàu.';
    } else if (tour.khuVuc == 'Vũng Tàu') {
      amThuc = 'Đặc sản Vũng Tàu: Bánh khọt giòn rụm, lẩu cá đuối, gỏi cá mai & yaourt Cô Tiên.';
    } else {
      amThuc = 'Đặc sản Cần Giờ: Lẩu cá dứa nấu măng chua, ghẹ hấp chợ Hàng Dương, dừa nước.';
    }

    // 4. Thời gian lý tưởng
    String thoiGianLyTuong;
    if (gop.contains('đom đóm')) {
      thoiGianLyTuong = 'Buổi chiều tối 15:00 – 20:30 quanh năm, đẹp nhất những tối ít trăng mùa khô.';
    } else if (gop.contains('núi dinh') || gop.contains('trekking')) {
      thoiGianLyTuong = 'Sáng sớm cuối tuần; Tháng 6 – Tháng 11 suối rừng đầy nước mát trong lành.';
    } else if (tour.khuVuc == 'Vũng Tàu' || tour.khuVuc == 'Liên tuyến') {
      thoiGianLyTuong = 'Đẹp nhất từ Tháng 11 – Tháng 5 (nắng ấm, biển êm, đi tàu/phà cực thuận lợi).';
    } else {
      thoiGianLyTuong = 'Quanh năm, mát nhất buổi sáng 07:00 – 11:00 trong tán rừng đước Cần Giờ.';
    }

    // 5. Bao gồm & Lưu ý chuẩn bị
    final luuYThem = gop.contains('sup') || gop.contains('lặn')
        ? 'Mang theo đồ bơi, túi chống nước điện thoại & dép kẹp.'
        : (gop.contains('trekking') || gop.contains('núi')
              ? 'Đi giày thể thao bám tốt, mang nón rộng vành & quần áo thấm hút.'
              : 'Mang theo nón, kem chống nắng, sạc dự phòng & giấy tờ tùy thân.');

    return ThongTinChuyenDiModel(
      diemThamQuan: diemThamQuan,
      amThuc: amThuc,
      phuongTien: phuongTien,
      thoiGianLyTuong: thoiGianLyTuong,
      diemTapTrung: diemTapTrung,
      baoGomVaLuuY:
          'Giá vé đã bao gồm phương tiện di chuyển, HDV chuyên tuyến & vé tham quan. $luuYThem',
    );
  }
}

/// Một đánh giá thực tế của khách đã trải nghiệm Tour.
class DanhGiaKhachModel {
  final int id;
  final int datChoId;
  final String tenKhach;
  final int soSaoTour;
  final int soSaoHdv;
  final String noiDung;
  final String? anhUrl;
  final String? taoLuc;
  final String? ngayDi;
  final String? tenHdv;

  const DanhGiaKhachModel({
    required this.id,
    required this.datChoId,
    required this.tenKhach,
    required this.soSaoTour,
    required this.soSaoHdv,
    required this.noiDung,
    this.anhUrl,
    this.taoLuc,
    this.ngayDi,
    this.tenHdv,
  });

  factory DanhGiaKhachModel.fromJson(Map<String, dynamic> json) {
    final rawAnh = json['anh_url']?.toString().trim() ?? '';
    final anhHopLe =
        rawAnh.isNotEmpty && !rawAnh.contains('photo-1511497584788-87676104235f')
            ? rawAnh
            : null;
    return DanhGiaKhachModel(
      id: soNguyen(json['id']),
      datChoId: soNguyen(json['dat_cho_id']),
      tenKhach: json['ten_khach']?.toString().trim().isNotEmpty == true
          ? json['ten_khach'].toString().trim()
          : 'Khách du lịch EcoTour',
      soSaoTour: soNguyen(json['so_sao_tour'], 5),
      soSaoHdv: soNguyen(json['so_sao_hdv'], 5),
      noiDung: json['noi_dung']?.toString().trim() ?? '',
      anhUrl: anhHopLe,
      taoLuc: json['tao_luc']?.toString(),
      ngayDi: json['ngay_di']?.toString(),
      tenHdv: json['ten_hdv']?.toString(),
    );
  }
}

/// Tổng hợp thống kê sao & danh sách nhận xét của một Tour.
class DanhGiaTourTongHopModel {
  final int tongLuot;
  final double diemTrungBinhTour;
  final double diemTrungBinhHdv;
  final Map<int, int> phanBoSao;
  final List<DanhGiaKhachModel> dsDanhGia;

  const DanhGiaTourTongHopModel({
    required this.tongLuot,
    required this.diemTrungBinhTour,
    required this.diemTrungBinhHdv,
    required this.phanBoSao,
    required this.dsDanhGia,
  });

  factory DanhGiaTourTongHopModel.fromJson(Map<String, dynamic> json) {
    final tk = json['thongKe'] is Map
        ? Map<String, dynamic>.from(json['thongKe'] as Map)
        : <String, dynamic>{};
    final rawPb = tk['phanBoSao'] is Map
        ? Map<String, dynamic>.from(tk['phanBoSao'] as Map)
        : <String, dynamic>{};
    final Map<int, int> pb = {
      for (int s = 5; s >= 1; s--) s: soNguyen(rawPb['$s']),
    };

    final ds = (json['duLieu'] as List? ?? [])
        .map(
          (e) => DanhGiaKhachModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    return DanhGiaTourTongHopModel(
      tongLuot: soNguyen(tk['tongLuot'], ds.length),
      diemTrungBinhTour:
          double.tryParse(tk['diemTrungBinhTour']?.toString() ?? '') ?? 5.0,
      diemTrungBinhHdv:
          double.tryParse(tk['diemTrungBinhHdv']?.toString() ?? '') ?? 5.0,
      phanBoSao: pb,
      dsDanhGia: ds,
    );
  }
}
