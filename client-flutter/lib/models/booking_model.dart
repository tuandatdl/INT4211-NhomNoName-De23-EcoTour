// Model dữ liệu cho luồng đặt chỗ, vé QR và đơn của tôi (phần của TV4).
// Tên khóa JSON giữ nguyên snake_case khớp cột CSDL theo quy chuẩn chung của nhóm.

/// Đọc số nguyên an toàn: PostgreSQL có lúc trả số dạng chuỗi (SUM, COUNT, NUMERIC).
int soNguyen(dynamic v, [int macDinh = 0]) {
  if (v == null) return macDinh;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ??
      double.tryParse(v.toString())?.toInt() ??
      macDinh;
}

/// Cột DATE của PostgreSQL về JSON dạng "2026-11-20T00:00:00.000Z" -> hiển thị "20/11/2026".
String ngayHienThi(String raw) {
  final d = DateTime.tryParse(raw);
  if (d == null) return raw;
  final local = d.toLocal();
  final dd = local.day.toString().padLeft(2, '0');
  final mm = local.month.toString().padLeft(2, '0');
  return '$dd/$mm/${local.year}';
}

class SuatModel {
  final int id;
  final int tourId;
  final String ngayDi;
  final String gioTapTrung;
  final String diemTapTrung;
  final String phuongTien;
  final int soCho;
  final int soChoConLai;
  final String? tenHdv;
  final String? sdtHdv;
  final String trangThai;

  SuatModel({
    required this.id,
    required this.tourId,
    required this.ngayDi,
    required this.gioTapTrung,
    required this.diemTapTrung,
    required this.phuongTien,
    required this.soCho,
    required this.soChoConLai,
    this.tenHdv,
    this.sdtHdv,
    required this.trangThai,
  });

  /// Suất chỉ nhận khách khi đang mở bán và còn chỗ (máy chủ vẫn kiểm tra lại khi đặt).
  bool get conNhanKhach =>
      soChoConLai > 0 && (trangThai == 'NHAN_KHACH' || trangThai == 'MO_BAN');

  factory SuatModel.fromJson(Map<String, dynamic> json) {
    final soCho = soNguyen(json['so_cho']);
    return SuatModel(
      id: soNguyen(json['id']),
      tourId: soNguyen(json['tour_id']),
      ngayDi: json['ngay_di']?.toString() ?? '',
      gioTapTrung: json['gio_tap_trung']?.toString() ?? '',
      diemTapTrung: json['diem_tap_trung']?.toString() ?? '',
      phuongTien: json['phuong_tien']?.toString() ?? '',
      soCho: soCho,
      soChoConLai: soNguyen(json['so_cho_con_lai'], soCho),
      tenHdv: json['ten_hdv']?.toString(),
      sdtHdv: json['sdt_hdv']?.toString(),
      trangThai: json['trang_thai']?.toString() ?? 'NHAN_KHACH',
    );
  }
}

class HanhKhachModel {
  String hoTen;
  int? namSinh;
  String? sdt;
  String loaiVe; // 'NGUOI_LON' hoac 'TRE_EM'

  HanhKhachModel({
    this.hoTen = '',
    this.namSinh,
    this.sdt,
    required this.loaiVe,
  });

  // Khóa camelCase theo đúng body mà API POST /dat-cho đọc
  Map<String, dynamic> toJson() {
    final sdtClean = sdt?.trim().replaceAll(RegExp(r'[\s.-]'), '');
    return {
      'hoTen': hoTen.trim(),
      if (namSinh != null && namSinh! > 0) 'namSinh': namSinh,
      if (sdtClean != null && sdtClean.isNotEmpty) 'sdt': sdtClean,
      'loaiVe': loaiVe,
    };
  }
}

class DichVuKemModel {
  final int id;
  final String ten;
  final int gia;
  final String donVi;
  int soLuong;

  DichVuKemModel({
    required this.id,
    required this.ten,
    required this.gia,
    required this.donVi,
    this.soLuong = 0,
  });

  factory DichVuKemModel.fromJson(Map<String, dynamic> json) {
    return DichVuKemModel(
      id: soNguyen(json['id']),
      ten: json['ten']?.toString() ?? '',
      gia: soNguyen(json['gia']),
      donVi: json['don_vi']?.toString() ?? '',
      soLuong: soNguyen(json['so_luong']),
    );
  }

  Map<String, dynamic> toDatDichVuJson() => {
    'dichVuId': id,
    'soLuong': soLuong,
  };

  /// Xác định dịch vụ có nổi bật / phù hợp cao với tuyến tour đang đặt hay không.
  bool phuHopVoiTour({required String tenTour, int soNgay = 1}) {
    final dv = ten.toLowerCase();
    final tour = tenTour.toLowerCase();

    if (dv.contains('bảo hiểm') || dv.contains('chụp ảnh')) return true;
    if (dv.contains('lều') && (soNgay >= 2 || tour.contains('cắm trại'))) {
      return true;
    }
    if (dv.contains('hồ mây') &&
        (tour.contains('vũng tàu') || tour.contains('hồ mây'))) {
      return true;
    }
    if ((dv.contains('tàu cao tốc') || dv.contains('vip')) &&
        (tour.contains('tàu cao tốc') || tour.contains('liên tuyến'))) {
      return true;
    }
    if (dv.contains('sup') &&
        (tour.contains('rừng') ||
            tour.contains('cần giờ') ||
            tour.contains('sup'))) {
      return true;
    }
    if (dv.contains('bbq') &&
        (soNgay >= 2 || tour.contains('hải sản') || tour.contains('cần giờ'))) {
      return true;
    }
    if (dv.contains('xe đạp') &&
        (tour.contains('xe đạp') ||
            tour.contains('làng chài') ||
            tour.contains('vũng tàu'))) {
      return true;
    }
    return false;
  }
}

class DatChoItemModel {
  final int id;
  final int suatId;
  final int tourId;
  final String tenTour;
  final String? anhTour;
  final String ngayDi;
  final String gioTapTrung;
  final String diemTapTrung;
  final String? phuongTien;
  final int soNguoiLon;
  final int soTreEm;
  final int tongTien;
  final int tienHoan;
  final String maVe;
  final String
  trangThai; // 'DA_DAT', 'DA_XAC_NHAN', 'DA_CHECKIN', 'HOAN_TAT', 'DA_HUY'
  final String? trangThaiSuat;
  final String? maKhuyenMai;
  final int tienGiam;
  final bool daDanhGia;
  final String? datLuc;

  DatChoItemModel({
    required this.id,
    required this.suatId,
    required this.tourId,
    required this.tenTour,
    this.anhTour,
    required this.ngayDi,
    required this.gioTapTrung,
    required this.diemTapTrung,
    this.phuongTien,
    required this.soNguoiLon,
    required this.soTreEm,
    required this.tongTien,
    required this.tienHoan,
    required this.maVe,
    required this.trangThai,
    this.trangThaiSuat,
    this.maKhuyenMai,
    this.tienGiam = 0,
    this.daDanhGia = false,
    this.datLuc,
  });

  bool get suatDaHoanTat =>
      trangThaiSuat == 'HOAN_TAT' || trangThaiSuat == 'DA_HOAN_TAT';

  bool get suatDangKhoiHanh =>
      trangThaiSuat == 'KHOI_HANH' || trangThai == 'KHOI_HANH';

  bool get daHuy => trangThai == 'DA_HUY' || trangThaiSuat == 'DA_HUY';

  bool get daCheckIn => trangThai == 'DA_CHECKIN';

  bool get _coTrangThaiSuat =>
      trangThaiSuat != null && trangThaiSuat!.trim().isNotEmpty;

  /// Đơn hoàn tất: khi suất đã HOAN_TAT/DA_HOAN_TAT và đơn đã check-in/hoàn tất
  /// (hoặc dữ liệu cũ không có trangThaiSuat nhưng đơn ở HOAN_TAT/DA_HOAN_TAT).
  /// Tuyệt đối không coi là hoàn tất khi đang KHOI_HANH hoặc suất chưa hoàn tất.
  bool get daHoanTat =>
      !daHuy &&
      !suatDangKhoiHanh &&
      (_coTrangThaiSuat
          ? (suatDaHoanTat &&
                (trangThai == 'HOAN_TAT' ||
                    trangThai == 'DA_HOAN_TAT' ||
                    daCheckIn))
          : (trangThai == 'HOAN_TAT' || trangThai == 'DA_HOAN_TAT'));

  // Backend dùng 'DA_DAT' (dữ liệu seed) và 'DA_XAC_NHAN' (đơn tạo qua POST /dat-cho)
  bool get dangHieuLuc =>
      !daHuy &&
      !daHoanTat &&
      (trangThai == 'DA_DAT' || trangThai == 'DA_XAC_NHAN');

  bool get coTheHuy => dangHieuLuc && !suatDangKhoiHanh && !suatDaHoanTat;

  /// Nhóm tiến trình chuẩn dùng cho 5 chip lọc (đồng bộ 100% với Admin Android).
  String get nhomTrangThai {
    if (daHuy) return 'DA_HUY';
    if (daHoanTat) return 'HOAN_TAT';
    if (daCheckIn) return 'DA_CHECKIN';
    return 'HIEU_LUC';
  }

  /// Trạng thái nhãn hiển thị chi tiết trên thẻ đơn.
  String get trangThaiHienThi {
    if (daHuy) return 'DA_HUY';
    if (daHoanTat) return 'HOAN_TAT';
    if (daCheckIn) return 'DA_CHECKIN';
    if (suatDangKhoiHanh) return 'KHOI_HANH';
    return trangThai;
  }

  /// Chỉ cho phép đánh giá 1 lần sau khi chuyến đi đã HOÀN TẤT (đã điểm danh tham gia).
  bool get coTheDanhGia => !daHuy && !daDanhGia && daHoanTat;

  factory DatChoItemModel.fromJson(Map<String, dynamic> json) {
    return DatChoItemModel(
      id: soNguyen(json['id']),
      suatId: soNguyen(json['suat_id']),
      tourId: soNguyen(json['tour_id']),
      tenTour: json['ten_tour']?.toString() ?? '',
      anhTour: json['anh_tour']?.toString(),
      ngayDi: json['ngay_di']?.toString() ?? '',
      gioTapTrung: json['gio_tap_trung']?.toString() ?? '',
      diemTapTrung: json['diem_tap_trung']?.toString() ?? '',
      phuongTien: json['phuong_tien']?.toString(),
      soNguoiLon: soNguyen(json['so_nguoi_lon']),
      soTreEm: soNguyen(json['so_tre_em']),
      tongTien: soNguyen(json['tong_tien']),
      tienHoan: soNguyen(json['tien_hoan']),
      maVe: json['ma_ve']?.toString() ?? '',
      trangThai: json['trang_thai']?.toString() ?? 'DA_XAC_NHAN',
      trangThaiSuat: json['trang_thai_suat']?.toString(),
      maKhuyenMai: json['ma_khuyen_mai']?.toString(),
      tienGiam: soNguyen(json['tien_giam']),
      daDanhGia: json['da_danh_gia'] == true,
      datLuc: json['dat_luc']?.toString(),
    );
  }
}

/// Hành khách trên vé, kèm trạng thái đã được HDV quét điểm danh hay chưa.
class HanhKhachVeModel {
  final int id;
  final String hoTen;
  final int? namSinh;
  final String? sdt;
  final String? cccd;
  final String loaiVe;
  final String? thoiDiemDiemDanh;

  HanhKhachVeModel({
    required this.id,
    required this.hoTen,
    this.namSinh,
    this.sdt,
    this.cccd,
    required this.loaiVe,
    this.thoiDiemDiemDanh,
  });

  bool get daDiemDanh => thoiDiemDiemDanh != null;

  factory HanhKhachVeModel.fromJson(Map<String, dynamic> json) {
    final ns = soNguyen(json['nam_sinh'], 0);
    return HanhKhachVeModel(
      id: soNguyen(json['id']),
      hoTen: json['ho_ten']?.toString() ?? '',
      namSinh: ns > 0 ? ns : null,
      sdt: json['sdt']?.toString(),
      cccd: json['cccd']?.toString(),
      loaiVe: json['loai_ve']?.toString() ?? 'NGUOI_LON',
      thoiDiemDiemDanh: json['thoi_diem_diem_danh']?.toString(),
    );
  }
}

class VeChiTietModel {
  final int id;
  final String maVe;
  final String tenTour;
  final int soNgay;
  final String ngayDi;
  final String gioTapTrung;
  final String diemTapTrung;
  final String phuongTien;
  final String? hoTenHdv;
  final String? sdtHdv;
  final String hoTenKhach;
  final String? sdtKhach;
  final int soNguoiLon;
  final int soTreEm;
  final int tongTien;
  final String? maKhuyenMai;
  final int tienGiam;
  final int tienHoan;
  final String trangThai;
  final String? trangThaiSuat;
  final String? datLuc;
  final List<HanhKhachVeModel> dsHanhKhach;
  final List<DichVuKemModel> dsDichVu;
  final bool daDiemDanhDu;

  VeChiTietModel({
    required this.id,
    required this.maVe,
    required this.tenTour,
    required this.soNgay,
    required this.ngayDi,
    required this.gioTapTrung,
    required this.diemTapTrung,
    required this.phuongTien,
    this.hoTenHdv,
    this.sdtHdv,
    required this.hoTenKhach,
    this.sdtKhach,
    required this.soNguoiLon,
    required this.soTreEm,
    required this.tongTien,
    this.maKhuyenMai,
    this.tienGiam = 0,
    required this.tienHoan,
    required this.trangThai,
    this.trangThaiSuat,
    this.datLuc,
    required this.dsHanhKhach,
    required this.dsDichVu,
    required this.daDiemDanhDu,
  });

  /// Tổng tiền dịch vụ kèm, dùng để tách bảng kê (tổng tiền vẫn lấy từ máy chủ).
  int get tienDichVu => dsDichVu.fold(0, (s, dv) => s + dv.gia * dv.soLuong);
  int get tienVe => tongTien + tienGiam - tienDichVu;
  bool get daHuy => trangThai == 'DA_HUY' || trangThaiSuat == 'DA_HUY';

  bool get daHoanTat {
    if (daHuy || trangThaiSuat == 'KHOI_HANH' || trangThai == 'KHOI_HANH') {
      return false;
    }
    final coSuat = trangThaiSuat != null && trangThaiSuat!.trim().isNotEmpty;
    final suatXong =
        trangThaiSuat == 'HOAN_TAT' || trangThaiSuat == 'DA_HOAN_TAT';
    final donXong =
        trangThai == 'HOAN_TAT' ||
        trangThai == 'DA_HOAN_TAT' ||
        trangThai == 'DA_CHECKIN';
    if (coSuat) {
      return suatXong && donXong;
    }
    return trangThai == 'HOAN_TAT' || trangThai == 'DA_HOAN_TAT';
  }

  factory VeChiTietModel.fromJson(Map<String, dynamic> json) {
    final dsHk = (json['hanh_khach'] as List? ?? [])
        .map(
          (e) => HanhKhachVeModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    final dsDv = (json['dich_vu_kem'] as List? ?? [])
        .map(
          (e) => DichVuKemModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    return VeChiTietModel(
      id: soNguyen(json['id']),
      maVe: json['ma_ve']?.toString() ?? '',
      tenTour: json['ten_tour']?.toString() ?? '',
      soNgay: soNguyen(json['so_ngay'], 1),
      ngayDi: json['ngay_di']?.toString() ?? '',
      gioTapTrung: json['gio_tap_trung']?.toString() ?? '',
      diemTapTrung: json['diem_tap_trung']?.toString() ?? '',
      phuongTien: json['phuong_tien']?.toString() ?? '',
      hoTenHdv: json['ho_ten_hdv']?.toString(),
      sdtHdv: json['sdt_hdv']?.toString(),
      hoTenKhach: json['ho_ten_khach']?.toString() ?? '',
      sdtKhach: json['sdt_khach']?.toString(),
      soNguoiLon: soNguyen(json['so_nguoi_lon']),
      soTreEm: soNguyen(json['so_tre_em']),
      tongTien: soNguyen(json['tong_tien']),
      maKhuyenMai: json['ma_khuyen_mai']?.toString(),
      tienGiam: soNguyen(json['tien_giam']),
      tienHoan: soNguyen(json['tien_hoan']),
      trangThai: json['trang_thai']?.toString() ?? 'DA_XAC_NHAN',
      trangThaiSuat: json['trang_thai_suat']?.toString(),
      datLuc: json['dat_luc']?.toString(),
      dsHanhKhach: dsHk,
      dsDichVu: dsDv,
      daDiemDanhDu: json['da_diem_danh_du'] == true,
    );
  }
}

/// Mã khuyến mãi / voucher ưu đãi khi đặt tour EcoTour.
class KhuyenMaiModel {
  final int id;
  final String ma;
  final String tieuDe;
  final String moTa;
  final int phanTramGiam;
  final int giamToiDa;
  final int giamCoDinh;
  final int donToiThieu;
  final int khachToiThieu;
  final int? gioiHanLuot;
  final int daSuDung;
  final String trangThai;

  const KhuyenMaiModel({
    this.id = 0,
    required this.ma,
    required this.tieuDe,
    required this.moTa,
    this.phanTramGiam = 0,
    this.giamToiDa = 0,
    this.giamCoDinh = 0,
    this.donToiThieu = 0,
    this.khachToiThieu = 1,
    this.gioiHanLuot,
    this.daSuDung = 0,
    this.trangThai = 'HOAT_DONG',
  });

  factory KhuyenMaiModel.fromJson(Map<String, dynamic> json) {
    final loai = (json['loai_giam']?.toString() ?? 'CO_DINH').toUpperCase();
    final giaTri = soNguyen(json['gia_tri']);
    return KhuyenMaiModel(
      id: soNguyen(json['id']),
      ma: (json['ma']?.toString() ?? '').trim().toUpperCase(),
      tieuDe: json['tieu_de']?.toString() ?? '',
      moTa: json['mo_ta']?.toString() ?? '',
      phanTramGiam: loai == 'PHAN_TRAM' ? giaTri : 0,
      giamToiDa: soNguyen(json['giam_toi_da']),
      giamCoDinh: loai == 'PHAN_TRAM' ? 0 : giaTri,
      donToiThieu: soNguyen(json['don_toi_thieu']),
      khachToiThieu: soNguyen(json['so_khach_toi_thieu'], 1),
      gioiHanLuot: json['gioi_han_luot'] == null
          ? null
          : soNguyen(json['gioi_han_luot']),
      daSuDung: soNguyen(json['da_su_dung']),
      trangThai: json['trang_thai']?.toString() ?? 'HOAT_DONG',
    );
  }

  String? kiemTraDieuKien({required int tongGoc, required int tongKhach}) {
    if (trangThai != 'HOAT_DONG') {
      return 'Mã $ma hiện đang tạm ngưng áp dụng';
    }
    if (gioiHanLuot != null && daSuDung >= gioiHanLuot!) {
      return 'Mã $ma đã hết lượt sử dụng';
    }
    if (tongKhach < khachToiThieu) {
      return 'Mã $ma áp dụng cho đoàn từ $khachToiThieu khách trở lên';
    }
    if (tongGoc < donToiThieu) {
      return 'Mã $ma áp dụng cho đơn từ ${donToiThieu ~/ 1000}k trở lên';
    }
    return null;
  }

  int tinhTienGiam({required int tongGoc, required int tongKhach}) {
    if (kiemTraDieuKien(tongGoc: tongGoc, tongKhach: tongKhach) != null) {
      return 0;
    }
    int giam = giamCoDinh;
    if (phanTramGiam > 0) {
      giam = (tongGoc * phanTramGiam / 100).round();
      if (giamToiDa > 0 && giam > giamToiDa) {
        giam = giamToiDa;
      }
    }
    return giam > tongGoc ? tongGoc : giam;
  }
}

const List<KhuyenMaiModel> dsKhuyenMaiEcoTour = [
  KhuyenMaiModel(
    ma: 'ECOTOUR10',
    tieuDe: 'Giảm 10% (tối đa 150k)',
    moTa: 'Áp dụng cho mọi tuyến du lịch sinh thái',
    phanTramGiam: 10,
    giamToiDa: 150000,
  ),
  KhuyenMaiModel(
    ma: 'XANH50',
    tieuDe: 'Giảm ngay 50.000đ',
    moTa: 'Đơn đặt tour từ 400.000đ trở lên',
    giamCoDinh: 50000,
    donToiThieu: 400000,
  ),
  KhuyenMaiModel(
    ma: 'NHOM4',
    tieuDe: 'Ưu đãi nhóm: Giảm 100.000đ',
    moTa: 'Dành cho đoàn từ 4 hành khách trở lên',
    giamCoDinh: 100000,
    khachToiThieu: 4,
  ),
  KhuyenMaiModel(
    ma: 'LIENTUYEN100',
    tieuDe: 'Giảm sâu 120.000đ',
    moTa: 'Áp dụng đơn giá trị từ 1.200.000đ',
    giamCoDinh: 120000,
    donToiThieu: 1200000,
  ),
];

KhuyenMaiModel? timKhuyenMaiTheoMa(String raw) {
  final code = raw.trim().toUpperCase();
  for (final km in dsKhuyenMaiEcoTour) {
    if (km.ma == code) return km;
  }
  return null;
}

/// Thông báo cập nhật trạng thái chuyến đi của khách hàng
/// (Đặt chỗ -> Điểm danh -> Khởi hành -> Hoàn tất / Đã hủy).
class ThongBaoModel {
  final int id;
  final int? datChoId;
  final int? tourId;
  final String loai; // DAT_CHO, DA_CHECKIN, KHOI_HANH, HOAN_TAT, DA_HUY
  final String tieuDe;
  final String noiDung;
  bool daDoc;
  final String? taoLuc;
  final String? maVe;
  final String? tenTour;
  final String? ngayDi;
  final String? gioTapTrung;
  final String? diemTapTrung;
  final String? trangThaiDon;
  final String? trangThaiSuat;
  final int tongTien;
  final int tienHoan;
  final bool daDanhGia;

  ThongBaoModel({
    required this.id,
    this.datChoId,
    this.tourId,
    required this.loai,
    required this.tieuDe,
    required this.noiDung,
    this.daDoc = false,
    this.taoLuc,
    this.maVe,
    this.tenTour,
    this.ngayDi,
    this.gioTapTrung,
    this.diemTapTrung,
    this.trangThaiDon,
    this.trangThaiSuat,
    this.tongTien = 0,
    this.tienHoan = 0,
    this.daDanhGia = false,
  });

  bool get _suatHoanTat =>
      trangThaiSuat == 'HOAN_TAT' || trangThaiSuat == 'DA_HOAN_TAT';

  bool get _dangKhoiHanh =>
      loai == 'KHOI_HANH' ||
      trangThaiSuat == 'KHOI_HANH' ||
      trangThaiDon == 'KHOI_HANH';

  bool get _coTrangThaiSuat =>
      trangThaiSuat != null && trangThaiSuat!.trim().isNotEmpty;

  bool get laHoanTat =>
      !laDaHuy &&
      !_dangKhoiHanh &&
      (_coTrangThaiSuat
          ? _suatHoanTat
          : (loai == 'HOAN_TAT' ||
                trangThaiDon == 'HOAN_TAT' ||
                trangThaiDon == 'DA_HOAN_TAT'));

  bool get laDaHuy =>
      loai == 'DA_HUY' ||
      trangThaiDon == 'DA_HUY' ||
      trangThaiSuat == 'DA_HUY';

  bool get coTheDanhGia =>
      datChoId != null &&
      !daDanhGia &&
      !laDaHuy &&
      !_dangKhoiHanh &&
      (_coTrangThaiSuat
          ? (_suatHoanTat &&
                (trangThaiDon == 'HOAN_TAT' ||
                    trangThaiDon == 'DA_HOAN_TAT' ||
                    trangThaiDon == 'DA_CHECKIN'))
          : (loai == 'HOAN_TAT' &&
                (trangThaiDon == 'HOAN_TAT' ||
                    trangThaiDon == 'DA_HOAN_TAT')));

  DatChoItemModel? taoDonTamDeDanhGia() {
    if (datChoId == null) return null;
    return DatChoItemModel(
      id: datChoId!,
      suatId: 0,
      tourId: tourId ?? 0,
      tenTour: tenTour ?? tieuDe,
      ngayDi: ngayDi ?? '',
      gioTapTrung: gioTapTrung ?? '',
      diemTapTrung: diemTapTrung ?? '',
      soNguoiLon: 1,
      soTreEm: 0,
      tongTien: tongTien,
      tienHoan: tienHoan,
      maVe: maVe ?? '',
      trangThai: trangThaiDon ?? (loai == 'HOAN_TAT' ? 'HOAN_TAT' : 'DA_DAT'),
      trangThaiSuat:
          trangThaiSuat ?? (loai == 'HOAN_TAT' ? 'HOAN_TAT' : null),
      daDanhGia: daDanhGia,
      datLuc: taoLuc,
    );
  }

  factory ThongBaoModel.fromJson(Map<String, dynamic> json) {
    final dcId = soNguyen(json['dat_cho_id'], 0);
    final tId = soNguyen(json['tour_id'], 0);
    return ThongBaoModel(
      id: soNguyen(json['id']),
      datChoId: dcId > 0 ? dcId : null,
      tourId: tId > 0 ? tId : null,
      loai: (json['loai']?.toString() ?? 'CAP_NHAT').toUpperCase(),
      tieuDe: json['tieu_de']?.toString() ?? 'Cập nhật chuyến đi',
      noiDung: json['noi_dung']?.toString() ?? '',
      daDoc: json['da_doc'] == true,
      taoLuc: json['tao_luc']?.toString(),
      maVe: json['ma_ve']?.toString(),
      tenTour: json['ten_tour']?.toString(),
      ngayDi: json['ngay_di']?.toString(),
      gioTapTrung: json['gio_tap_trung']?.toString(),
      diemTapTrung: json['diem_tap_trung']?.toString(),
      trangThaiDon: json['trang_thai_don']?.toString(),
      trangThaiSuat: json['trang_thai_suat']?.toString(),
      tongTien: soNguyen(json['tong_tien']),
      tienHoan: soNguyen(json['tien_hoan']),
      daDanhGia: json['da_danh_gia'] == true,
    );
  }
}

class DanhSachThongBaoModel {
  final List<ThongBaoModel> duLieu;
  final int soChuaDoc;
  final bool dangDungDuPhong;

  const DanhSachThongBaoModel({
    required this.duLieu,
    required this.soChuaDoc,
    this.dangDungDuPhong = false,
  });
}
