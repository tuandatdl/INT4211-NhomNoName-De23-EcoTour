class TourModel {
  final int id;
  final String ten;
  final String moTa;
  final int soNgay;
  final int giaNguoiLon;
  final int giaTreEm;
  final String anhUrl;
  final String trangThai;

  TourModel({
    required this.id,
    required this.ten,
    required this.moTa,
    required this.soNgay,
    required this.giaNguoiLon,
    required this.giaTreEm,
    required this.anhUrl,
    required this.trangThai,
  });

  factory TourModel.fromJson(Map<String, dynamic> json) {
    return TourModel(
      id: json['id'] ?? 0,
      ten: json['ten'] ?? '',
      moTa: json['mo_ta'] ?? '',
      soNgay: json['so_ngay'] ?? 1,
      giaNguoiLon: json['gia_nguoi_lon'] ?? 0,
      giaTreEm: json['gia_tre_em'] ?? 0,
      anhUrl: json['anh_url'] ?? '',
      trangThai: json['trang_thai'] ?? 'DANG_MO',
    );
  }
}