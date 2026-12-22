import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ecotour_client/model/tour_model.dart';
import 'package:ecotour_client/models/booking_model.dart';

// Kiểm thử model với JSON lấy từ API Render thật (NhomNoName)
void main() {
  final m = jsonDecode(
    File('test/real_sample.json').readAsStringSync(encoding: utf8),
  ) as Map<String, dynamic>;

  test('Danh sách 15 Tour: parse đúng giá NUMERIC dạng chuỗi, đánh giá sao và phân loại khu vực', () {
    final ds = (m['tour'] as List)
        .map((e) => TourModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    expect(ds.length, 15);
    expect(ds.first.giaNguoiLon, 550000);
    expect(ds.first.giaTreEm, 350000);
    expect(ds.first.danhGiaSao, 5.0);
    expect(ds.where((t) => t.khuVuc == 'Cần Giờ').length, 7);
    expect(ds.where((t) => t.khuVuc == 'Vũng Tàu').length, 7);
    expect(ds.where((t) => t.khuVuc == 'Liên tuyến').length, 1);
  });

  test('Lịch trình chi tiết Tour: parse đúng các mốc giờ và điểm đến', () {
    final ds = (m['lich_trinh'] as List)
        .map(
          (e) => LichTrinhModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    expect(ds.length, 3);
    expect(ds.first.gio.isNotEmpty, true);
    expect(ds[1].tenDiemDen?.contains('Đảo Khỉ'), true);
  });

  test('Suất khởi hành: parse đúng số chỗ còn lại và trạng thái MO_BAN', () {
    final ds = (m['suat'] as List).map((e) => SuatModel.fromJson(e)).toList();
    expect(ds.length, 4);
    expect(ds.first.soChoConLai, 2);
    expect(ds.first.conNhanKhach, true);
  });

  test(
    'Đơn của tôi: parse tiền dạng chuỗi và trạng thái DA_DAT/DA_CHECKIN/DA_HUY',
    () {
      final ds = (m['don'] as List)
          .map((e) => DatChoItemModel.fromJson(e))
          .toList();
      expect(ds.isNotEmpty, true);
      expect(ds.any((d) => d.tongTien == 2840000), true);
      expect(ds.firstWhere((d) => d.trangThai == 'DA_DAT').coTheHuy, true);
      expect(ds.firstWhere((d) => d.trangThai == 'DA_CHECKIN').coTheHuy, false);
    },
  );

  test('Vé chi tiết: hành khách, điểm danh, dịch vụ kèm', () {
    final v = VeChiTietModel.fromJson(Map<String, dynamic>.from(m['ve']));
    expect(v.maVe, 'ECO-202611-0192');
    expect(v.dsHanhKhach.length, 2);
    expect(v.dsHanhKhach.first.thoiDiemDiemDanh != null, true);
    expect(v.dsHanhKhach.last.thoiDiemDiemDanh, null);
    expect(v.dsDichVu.length, 1);
    expect(v.dsDichVu.first.soLuong, 1);
  });

  test('Dịch vụ kèm: danh sách bọc trong duLieu', () {
    final ds = ((m['dv'] as Map)['duLieu'] as List)
        .map((e) => DichVuKemModel.fromJson(e))
        .toList();
    expect(ds.length, 5);
    expect(ds.first.gia > 0, true);
  });

  test('Kiểm tra Tour Liên tuyến mới, định dạng ngày và gợi ý dịch vụ', () {
    final tourLienTuyen = TourModel.fromJson({
      'id': 16,
      'ten': 'Liên Tuyến Cần Giờ – Vũng Tàu 1 Ngày Bằng Tàu Cao Tốc Sinh Thái',
      'mo_ta': 'Tàu cao tốc sinh thái qua Vịnh Gành Rái',
      'so_ngay': 1,
      'gia_nguoi_lon': '890000.00',
      'gia_tre_em': '590000.00',
      'trang_thai': 'HOAT_DONG',
    });
    expect(tourLienTuyen.khuVuc, 'Liên tuyến');
    expect(ngayHienThi('2026-12-20'), '20/12/2026');

    final dvVip = DichVuKemModel(
      id: 8,
      ten: 'Nâng hạng ghế VIP tàu cao tốc & nước uống điện giải',
      gia: 120000,
      donVi: 'người',
    );
    final dvLeu = DichVuKemModel(
      id: 3,
      ten: 'Thuê lều cắm trại sinh thái cao cấp kèm đệm',
      gia: 200000,
      donVi: 'lều',
    );
    expect(dvVip.phuHopVoiTour(tenTour: tourLienTuyen.ten, soNgay: 1), true);
    expect(dvLeu.phuHopVoiTour(tenTour: tourLienTuyen.ten, soNgay: 1), false);
    expect(dvLeu.phuHopVoiTour(tenTour: tourLienTuyen.ten, soNgay: 2), true);

    final thongTin = ThongTinChuyenDiModel.tongHop(
      tour: tourLienTuyen,
      dsLichTrinh: const [],
      dsSuat: const [],
    );
    expect(thongTin.amThuc.isNotEmpty, true);
    expect(thongTin.thoiGianLyTuong.isNotEmpty, true);

    final dgTongHop = DanhGiaTourTongHopModel.fromJson({
      'thongKe': {
        'tongLuot': 1,
        'diemTrungBinhTour': 5.0,
        'diemTrungBinhHdv': 5.0,
        'phanBoSao': {'5': 1, '4': 0, '3': 0, '2': 0, '1': 0},
      },
      'duLieu': [
        {
          'id': 1,
          'dat_cho_id': 3,
          'so_sao_tour': 5,
          'so_sao_hdv': 5,
          'noi_dung': 'Tour xuất sắc!',
          'anh_url':
              'https://images.unsplash.com/photo-1511497584788-87676104235f',
          'ten_khach': 'Nguyễn Văn A',
        },
      ],
    });
    expect(dgTongHop.tongLuot, 1);
    expect(dgTongHop.dsDanhGia.first.tenKhach, 'Nguyễn Văn A');
    expect(dgTongHop.dsDanhGia.first.anhUrl, null);

    final km10 = timKhuyenMaiTheoMa('ECOTOUR10')!;
    expect(km10.tinhTienGiam(tongGoc: 1000000, tongKhach: 2), 100000);
    expect(km10.tinhTienGiam(tongGoc: 2000000, tongKhach: 2), 150000);
    final kmNhom4 = timKhuyenMaiTheoMa('NHOM4')!;
    expect(
      kmNhom4.kiemTraDieuKien(tongGoc: 1000000, tongKhach: 2) != null,
      true,
    );
    expect(kmNhom4.tinhTienGiam(tongGoc: 1000000, tongKhach: 4), 100000);

    final kmApi = KhuyenMaiModel.fromJson({
      'id': 9,
      'ma': 'he2026',
      'tieu_de': 'Hè rực rỡ 15%',
      'mo_ta': 'Giảm 15% tối đa 200k',
      'loai_giam': 'PHAN_TRAM',
      'gia_tri': '15.00',
      'giam_toi_da': '200000.00',
      'don_toi_thieu': '500000.00',
      'so_khach_toi_thieu': 2,
      'gioi_han_luot': 50,
      'da_su_dung': 10,
      'trang_thai': 'HOAT_DONG',
    });
    expect(kmApi.ma, 'HE2026');
    expect(kmApi.tinhTienGiam(tongGoc: 1000000, tongKhach: 2), 150000);
    expect(kmApi.tinhTienGiam(tongGoc: 2000000, tongKhach: 2), 200000);

    final donMoiDat = DatChoItemModel.fromJson({
      'id': 1,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-1',
      'trang_thai': 'DA_XAC_NHAN',
      'trang_thai_suat': 'MO_BAN',
    });
    expect(donMoiDat.coTheDanhGia, false);
    expect(donMoiDat.coTheHuy, true);

    final donKhoiHanh = DatChoItemModel.fromJson({
      'id': 11,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-11',
      'trang_thai': 'DA_XAC_NHAN',
      'trang_thai_suat': 'KHOI_HANH',
    });
    expect(donKhoiHanh.coTheHuy, false);
    expect(donKhoiHanh.coTheDanhGia, false);

    final donDaCheckIn = DatChoItemModel.fromJson({
      'id': 2,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-2',
      'trang_thai': 'DA_CHECKIN',
      'trang_thai_suat': 'KHOI_HANH',
    });
    // Mới check-in lên xe, chuyến chưa hoàn tất -> CHƯA được đánh giá
    expect(donDaCheckIn.coTheDanhGia, false);
    expect(donDaCheckIn.nhomTrangThai, 'DA_CHECKIN');

    final donHoanTatNhungSuatKhoiHanh = DatChoItemModel.fromJson({
      'id': 20,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-20',
      'trang_thai': 'HOAN_TAT',
      'trang_thai_suat': 'KHOI_HANH',
    });
    expect(donHoanTatNhungSuatKhoiHanh.daHoanTat, false);
    expect(donHoanTatNhungSuatKhoiHanh.coTheDanhGia, false);
    expect(donHoanTatNhungSuatKhoiHanh.trangThaiHienThi, 'KHOI_HANH');

    final tbKhoiHanh = ThongBaoModel.fromJson({
      'id': 1,
      'dat_cho_id': 20,
      'tour_id': 1,
      'loai': 'KHOI_HANH',
      'tieu_de': 'Chuyến đi đang khởi hành',
      'noi_dung': 'Đang đi',
      'trang_thai_don': 'HOAN_TAT',
      'trang_thai_suat': 'HOAN_TAT',
      'da_danh_gia': false,
    });
    expect(tbKhoiHanh.coTheDanhGia, false);

    final tbSuatKhoiHanh = ThongBaoModel.fromJson({
      'id': 2,
      'dat_cho_id': 20,
      'tour_id': 1,
      'loai': 'HOAN_TAT',
      'tieu_de': 'Chuyến đi',
      'noi_dung': 'Đang khởi hành',
      'trang_thai_don': 'HOAN_TAT',
      'trang_thai_suat': 'KHOI_HANH',
      'da_danh_gia': false,
    });
    expect(tbSuatKhoiHanh.coTheDanhGia, false);
    expect(tbSuatKhoiHanh.taoDonTamDeDanhGia()!.coTheDanhGia, false);

    final donHoanTat = DatChoItemModel.fromJson({
      'id': 21,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-21',
      'trang_thai': 'DA_CHECKIN',
      'trang_thai_suat': 'HOAN_TAT',
    });
    expect(donHoanTat.daHoanTat, true);
    expect(donHoanTat.nhomTrangThai, 'HOAN_TAT');
    expect(donHoanTat.coTheDanhGia, true);

    final donDaDanhGia = DatChoItemModel.fromJson({
      'id': 22,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': '1000000.00',
      'tien_hoan': '0.00',
      'ma_ve': 'VE-22',
      'trang_thai': 'HOAN_TAT',
      'trang_thai_suat': 'HOAN_TAT',
      'da_danh_gia': true,
    });
    expect(donDaDanhGia.coTheDanhGia, false);

    final donSuatHoanTatKhongCheckIn = DatChoItemModel.fromJson({
      'id': 3,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 0,
      'ma_ve': 'VE-3',
      'trang_thai': 'DA_DAT',
      'trang_thai_suat': 'HOAN_TAT',
    });
    // Suất đã hoàn tất nhưng khách không check-in -> KHÔNG cho đánh giá & không cho hủy
    expect(donSuatHoanTatKhongCheckIn.coTheDanhGia, false);
    expect(donSuatHoanTatKhongCheckIn.coTheHuy, false);

    final donDaHuy = DatChoItemModel.fromJson({
      'id': 4,
      'suat_id': 2,
      'tour_id': 1,
      'ten_tour': 'Tour Rừng Sác',
      'ngay_di': '2026-12-20',
      'gio_tap_trung': '07:00',
      'diem_tap_trung': 'Q1',
      'so_nguoi_lon': 2,
      'so_tre_em': 0,
      'tong_tien': 1000000,
      'tien_hoan': 1000000,
      'ma_ve': 'VE-4',
      'trang_thai': 'DA_HUY',
      'trang_thai_suat': 'HOAN_TAT',
    });
    expect(donDaHuy.coTheDanhGia, false);

    final hk = HanhKhachModel(
      hoTen: '',
      namSinh: 1998,
      sdt: '0901 234-567',
      loaiVe: 'NGUOI_LON',
    );
    final hkJson = hk.toJson();
    expect(hkJson['hoTen'], '');
    expect(hkJson['sdt'], '0901234567');
    expect(hkJson.containsKey('cccd'), false);
  });
}
