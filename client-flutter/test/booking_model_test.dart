import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecotour_client/models/booking_model.dart';

// Kiểm thử model với JSON lấy từ API Render thật (NhomNoName)
void main() {
  final m = jsonDecode(File('test/real_sample.json').readAsStringSync(encoding: utf8)) as Map<String, dynamic>;

  test('Suất khởi hành: parse đúng số chỗ còn lại và trạng thái MO_BAN', () {
    final ds = (m['suat'] as List).map((e) => SuatModel.fromJson(e)).toList();
    expect(ds.length, 4);
    expect(ds.first.soChoConLai, 2);
    expect(ds.first.conNhanKhach, true);
  });

  test('Đơn của tôi: parse tiền dạng chuỗi và trạng thái DA_DAT/DA_CHECKIN/DA_HUY', () {
    final ds = (m['don'] as List).map((e) => DatChoItemModel.fromJson(e)).toList();
    expect(ds.isNotEmpty, true);
    expect(ds.any((d) => d.tongTien == 2840000), true);
    expect(ds.firstWhere((d) => d.trangThai == 'DA_DAT').coTheHuy, true);
    expect(ds.firstWhere((d) => d.trangThai == 'DA_CHECKIN').coTheHuy, false);
  });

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
    final ds = ((m['dv'] as Map)['duLieu'] as List).map((e) => DichVuKemModel.fromJson(e)).toList();
    expect(ds.length, 5);
    expect(ds.first.gia > 0, true);
  });
}

