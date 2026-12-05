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
        gop.contains('cần thạnh');
    final coVungTau =
        gop.contains('vũng tàu') ||
        gop.contains('hồ mây') ||
        gop.contains('núi dinh') ||
        gop.contains('nghinh phong') ||
        gop.contains('núi nhỏ') ||
        gop.contains('bạch dinh');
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
    );
  }
}
