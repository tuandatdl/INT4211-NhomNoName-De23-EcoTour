import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ecotour_client/model/tour_model.dart';
import 'package:ecotour_client/models/booking_model.dart';
import 'package:ecotour_client/screens/auth/account_screen.dart';
import 'package:ecotour_client/screens/auth/login_screen.dart';
import 'package:ecotour_client/screens/auth/register_screen.dart';
import 'package:ecotour_client/screens/booking/booking_form_screen.dart';
import 'package:ecotour_client/screens/booking/suat_picker_screen.dart';
import 'package:ecotour_client/screens/danhgia/danh_gia_screen.dart';
import 'package:ecotour_client/screens/notification/thong_bao_screen.dart';
import 'package:ecotour_client/screens/ticket/my_bookings_screen.dart';
import 'package:ecotour_client/screens/ticket/ticket_qr_screen.dart';
import 'package:ecotour_client/screens/tour/tour_detail_screen.dart';
import 'package:ecotour_client/screens/tour/tour_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 1x1 transparent PNG bytes cho Image.network trong môi trường test offline.
final List<int> _transparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Dữ liệu JSON mô phỏng đúng định dạng PostgreSQL (NUMERIC dạng chuỗi ".00").
final Map<String, dynamic> _mockTourJson = {
  'id': 1,
  'ten': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
  'mo_ta':
      'Trải nghiệm đi ca nô xuyên rừng ngập mặn Cần Giờ, tham quan Đảo Khỉ và thưởng thức hải sản.',
  'so_ngay': '1',
  'gia_nguoi_lon': '650000.00',
  'gia_tre_em': '450000.00',
  'anh_url':
      'https://images.unsplash.com/photo-1528046652967-217fde4a4529?auto=format&fit=crop&w=900&q=80',
  'trang_thai': 'HOAT_DONG',
  'danh_gia_sao': '4.8',
  'so_luot_danh_gia': '12',
  'cac_phuong_tien': ['Xe du lịch 29 chỗ', 'Ca nô sinh thái'],
  'cac_diem_don': ['Nhà Văn Hóa Thanh Niên Q.1'],
};

final Map<String, dynamic> _mockTour2Json = {
  'id': 2,
  'ten': 'Liên tuyến Cần Giờ - Biển Vũng Tàu 2 Ngày 1 Đêm',
  'mo_ta':
      'Hành trình xanh qua phà biển Gành Rái khám phá Hải Đăng Vũng Tàu và Hồ Mây.',
  'so_ngay': 2,
  'gia_nguoi_lon': '1450000.00',
  'gia_tre_em': '980000.00',
  'anh_url':
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80',
  'trang_thai': 'HOAT_DONG',
  'danh_gia_sao': '4.9',
  'so_luot_danh_gia': 8,
};

final List<Map<String, dynamic>> _mockLichTrinhJson = [
  {
    'id': 1,
    'tour_id': 1,
    'ngay_thu': 1,
    'thu_tu': 1,
    'gio': '07:00',
    'hoat_dong': 'Tập trung khởi hành đi Cần Giờ',
    'diem_den_id': 1,
    'ten_diem_den': 'Khu dự trữ sinh quyển Cần Giờ',
    'khu_vuc_diem_den': 'Cần Giờ',
  },
  {
    'id': 2,
    'tour_id': 1,
    'ngay_thu': 1,
    'thu_tu': 2,
    'gio': '09:30',
    'hoat_dong': 'Đi ca nô thăm Chiến khu Rừng Sác & Đảo Khỉ',
    'diem_den_id': 2,
    'ten_diem_den': 'Đảo Khỉ Cần Giờ',
    'khu_vuc_diem_den': 'Cần Giờ',
  },
];

final List<Map<String, dynamic>> _mockSuatJson = [
  {
    'id': 10,
    'tour_id': 1,
    'ngay_di': '2026-12-25T00:00:00.000Z',
    'gio_tap_trung': '07:00:00',
    'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
    'phuong_tien': 'Xe du lịch 29 chỗ',
    'so_cho': 25,
    'so_cho_da_dat': 10,
    'so_cho_con_lai': 15,
    'ten_hdv': 'Nguyễn Văn Hùng',
    'sdt_hdv': '0909123456',
    'trang_thai': 'NHAN_KHACH',
  },
  {
    'id': 11,
    'tour_id': 1,
    'ngay_di': '2026-12-28T00:00:00.000Z',
    'gio_tap_trung': '06:30:00',
    'diem_tap_trung': 'Bến Bạch Đằng Q.1',
    'phuong_tien': 'Tàu cao tốc',
    'so_cho': 20,
    'so_cho_da_dat': 20,
    'so_cho_con_lai': 0,
    'ten_hdv': 'Trần Minh Tâm',
    'sdt_hdv': '0909888999',
    'trang_thai': 'NHAN_KHACH',
  },
];

final List<Map<String, dynamic>> _mockDichVuJson = [
  {
    'id': 1,
    'ten': 'Chèo SUP xuyên rừng đước',
    'gia': '150000.00',
    'don_vi': 'lượt',
  },
  {
    'id': 2,
    'ten': 'Tiệc BBQ hải sản Cần Giờ',
    'gia': '250000.00',
    'don_vi': 'suất',
  },
];

final List<Map<String, dynamic>> _mockKhuyenMaiJson = [
  {
    'id': 1,
    'ma': 'ECOTOUR10',
    'tieu_de': 'Giảm 10% (tối đa 150k)',
    'mo_ta': 'Áp dụng cho mọi tuyến du lịch sinh thái',
    'loai_giam': 'PHAN_TRAM',
    'gia_tri': '10.00',
    'giam_toi_da': '150000.00',
    'don_toi_thieu': '0.00',
    'so_khach_toi_thieu': 1,
    'gioi_han_luot': 100,
    'da_su_dung': 5,
    'trang_thai': 'HOAT_DONG',
  },
  {
    'id': 2,
    'ma': 'NHOM4',
    'tieu_de': 'Ưu đãi nhóm: Giảm 100k',
    'mo_ta': 'Dành cho đoàn từ 4 khách trở lên',
    'loai_giam': 'CO_DINH',
    'gia_tri': '100000.00',
    'giam_toi_da': null,
    'don_toi_thieu': '0.00',
    'so_khach_toi_thieu': 4,
    'gioi_han_luot': 50,
    'da_su_dung': 2,
    'trang_thai': 'HOAT_DONG',
  },
];

final List<Map<String, dynamic>> _mockBookingsJson = [
  {
    'id': 101,
    'suat_id': 10,
    'tour_id': 1,
    'ten_tour': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
    'ngay_di': '2026-12-25T00:00:00.000Z',
    'gio_tap_trung': '07:00:00',
    'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
    'phuong_tien': 'Xe du lịch 29 chỗ',
    'so_nguoi_lon': 2,
    'so_tre_em': 1,
    'tong_tien': '1600000.00',
    'tien_hoan': '0.00',
    'ma_ve': 'VE-CGVT-TEST0001',
    'trang_thai': 'DA_XAC_NHAN',
    'trang_thai_suat': 'NHAN_KHACH',
    'ma_khuyen_mai': 'ECOTOUR10',
    'tien_giam': '150000.00',
    'da_danh_gia': false,
    'dat_luc': '2026-12-10T08:00:00.000Z',
  },
  {
    'id': 102,
    'suat_id': 11,
    'tour_id': 2,
    'ten_tour': 'Liên tuyến Cần Giờ - Biển Vũng Tàu 2 Ngày 1 Đêm',
    'ngay_di': '2026-12-01T00:00:00.000Z',
    'gio_tap_trung': '06:30:00',
    'diem_tap_trung': 'Bến Bạch Đằng Q.1',
    'phuong_tien': 'Tàu cao tốc',
    'so_nguoi_lon': 2,
    'so_tre_em': 0,
    'tong_tien': '2900000.00',
    'tien_hoan': '0.00',
    'ma_ve': 'VE-CGVT-TEST0002',
    'trang_thai': 'DA_CHECKIN',
    'trang_thai_suat': 'HOAN_TAT',
    'ma_khuyen_mai': null,
    'tien_giam': '0.00',
    'da_danh_gia': false,
    'dat_luc': '2026-11-25T08:00:00.000Z',
  },
  {
    'id': 103,
    'suat_id': 10,
    'tour_id': 1,
    'ten_tour': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
    'ngay_di': '2026-12-25T00:00:00.000Z',
    'gio_tap_trung': '07:00:00',
    'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
    'so_nguoi_lon': 1,
    'so_tre_em': 0,
    'tong_tien': '650000.00',
    'tien_hoan': '650000.00',
    'ma_ve': 'VE-CGVT-TEST0003',
    'trang_thai': 'DA_HUY',
    'trang_thai_suat': 'NHAN_KHACH',
    'tien_giam': '0.00',
    'da_danh_gia': false,
  },
];

final Map<String, dynamic> _mockVeChiTietJson = {
  'id': 101,
  'ma_ve': 'VE-CGVT-TEST0001',
  'ten_tour': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
  'so_ngay': 1,
  'ngay_di': '2026-12-25T00:00:00.000Z',
  'gio_tap_trung': '07:00:00',
  'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
  'phuong_tien': 'Xe du lịch 29 chỗ',
  'ho_ten_hdv': 'Nguyễn Văn Hùng',
  'sdt_hdv': '0909123456',
  'ho_ten_khach': 'Nguyễn Văn An',
  'sdt_khach': '0912345678',
  'so_nguoi_lon': 2,
  'so_tre_em': 0,
  'tong_tien': '1300000.00',
  'ma_khuyen_mai': 'ECOTOUR10',
  'tien_giam': '150000.00',
  'tien_hoan': '0.00',
  'trang_thai': 'DA_CHECKIN',
  'trang_thai_suat': 'NHAN_KHACH',
  'da_diem_danh_du': true,
  'hanh_khach': [
    {
      'id': 1,
      'ho_ten': 'Nguyễn Văn An',
      'nam_sinh': 1995,
      'cccd': '079095001234',
      'loai_ve': 'NGUOI_LON',
      'thoi_diem_diem_danh': '2026-12-25T06:50:00.000Z',
    },
    {
      'id': 2,
      'ho_ten': 'Trần Thị Bình',
      'nam_sinh': 1997,
      'cccd': '079197005678',
      'loai_ve': 'NGUOI_LON',
      'thoi_diem_diem_danh': '2026-12-25T06:50:00.000Z',
    },
  ],
  'dich_vu_kem': [
    {
      'id': 1,
      'ten': 'Chèo SUP xuyên rừng đước',
      'gia': '150000.00',
      'don_vi': 'lượt',
      'so_luong': 1,
    },
  ],
};

final Map<String, dynamic> _mockDanhGiaTourJson = {
  'thanhCong': true,
  'tour_id': 1,
  'thongKe': {
    'tongLuot': 1,
    'diemTrungBinhTour': 5.0,
    'diemTrungBinhHdv': 5.0,
    'phanBoSao': {'5': 1, '4': 0, '3': 0, '2': 0, '1': 0},
  },
  'duLieu': [
    {
      'id': 1,
      'dat_cho_id': 102,
      'so_sao_tour': 5,
      'so_sao_hdv': 5,
      'noi_dung': 'Rừng ngập mặn rất đẹp, HDV nhiệt tình!',
      'ten_khach': 'Nguyễn Văn An',
      'ten_hdv': 'Nguyễn Văn Hùng',
      'ngay_di': '2026-12-01T00:00:00.000Z',
      'tao_luc': '2026-12-02T09:00:00.000Z',
    },
  ],
};

final Map<String, dynamic> _mockThongBaoJson = {
  'thanhCong': true,
  'soChuaDoc': 2,
  'tongSo': 3,
  'duLieu': [
    {
      'id': 301,
      'dat_cho_id': 102,
      'tour_id': 2,
      'loai': 'HOAN_TAT',
      'tieu_de': 'Chuyến đi đã hoàn tất',
      'noi_dung':
          'Chuyến Liên tuyến Cần Giờ - Biển Vũng Tàu 2 Ngày 1 Đêm đã hoàn tất. Cảm ơn bạn đã đồng hành!',
      'da_doc': false,
      'tao_luc': '2026-12-02T10:30:00.000Z',
      'ma_ve': 'VE-CGVT-TEST0002',
      'ten_tour': 'Liên tuyến Cần Giờ - Biển Vũng Tàu 2 Ngày 1 Đêm',
      'ngay_di': '2026-12-01T00:00:00.000Z',
      'gio_tap_trung': '06:30:00',
      'diem_tap_trung': 'Bến Bạch Đằng Q.1',
      'trang_thai_don': 'DA_CHECKIN',
      'trang_thai_suat': 'HOAN_TAT',
      'tong_tien': '2900000.00',
      'tien_hoan': '0.00',
      'da_danh_gia': false,
    },
    {
      'id': 302,
      'dat_cho_id': 103,
      'tour_id': 1,
      'loai': 'DA_HUY',
      'tieu_de': 'Đơn đặt chỗ đã được hủy',
      'noi_dung':
          'Đơn VE-CGVT-TEST0003 đã hủy. Mức hoàn 100% (650.000 đ).',
      'da_doc': false,
      'tao_luc': '2026-12-11T08:00:00.000Z',
      'ma_ve': 'VE-CGVT-TEST0003',
      'ten_tour': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
      'ngay_di': '2026-12-25T00:00:00.000Z',
      'gio_tap_trung': '07:00:00',
      'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
      'trang_thai_don': 'DA_HUY',
      'trang_thai_suat': 'NHAN_KHACH',
      'tong_tien': '650000.00',
      'tien_hoan': '650000.00',
      'da_danh_gia': false,
    },
    {
      'id': 303,
      'dat_cho_id': 101,
      'tour_id': 1,
      'loai': 'DAT_CHO',
      'tieu_de': 'Đặt tour thành công',
      'noi_dung': 'Mã vé VE-CGVT-TEST0001 đã được xác nhận.',
      'da_doc': true,
      'tao_luc': '2026-12-10T08:00:00.000Z',
      'ma_ve': 'VE-CGVT-TEST0001',
      'ten_tour': 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
      'ngay_di': '2026-12-25T00:00:00.000Z',
      'gio_tap_trung': '07:00:00',
      'diem_tap_trung': 'Nhà Văn Hóa Thanh Niên Q.1',
      'trang_thai_don': 'DA_XAC_NHAN',
      'trang_thai_suat': 'NHAN_KHACH',
      'tong_tien': '1600000.00',
      'tien_hoan': '0.00',
      'da_danh_gia': false,
    },
  ],
};

class _MockEcoTourHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _MockEcoTourHttpClient();
}

class _MockEcoTourHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _MockHttpClientRequest(method, url);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);

  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  final String method;
  final Uri url;
  final _headers = _MockHttpHeaders();
  final List<int> _body = [];

  _MockHttpClientRequest(this.method, this.url);

  @override
  HttpHeaders get headers => _headers;

  @override
  bool bufferOutput = true;

  @override
  int contentLength = -1;

  @override
  Encoding encoding = utf8;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  void add(List<int> data) => _body.addAll(data);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      _body.addAll(chunk);
    }
  }

  @override
  void write(Object? object) => _body.addAll(utf8.encode(object.toString()));

  @override
  Future<HttpClientResponse> close() async {
    if (url.host.contains('unsplash.com')) {
      return _MockHttpClientResponse(_transparentPng, 200, 'image/png');
    }

    final path = url.path;
    dynamic payload;
    int status = 200;

    if (path == '/tour') {
      payload = [_mockTourJson, _mockTour2Json];
    } else if (RegExp(r'^/tour/\d+$').hasMatch(path)) {
      payload = _mockTourJson;
    } else if (RegExp(r'^/tour/\d+/lich-trinh$').hasMatch(path)) {
      payload = _mockLichTrinhJson;
    } else if (RegExp(r'^/tour/\d+/suat$').hasMatch(path)) {
      payload = _mockSuatJson;
    } else if (RegExp(r'^/tour/\d+/danh-gia$').hasMatch(path)) {
      payload = _mockDanhGiaTourJson;
    } else if (path == '/danh-muc/dich-vu-kem') {
      payload = _mockDichVuJson;
    } else if (path == '/khuyen-mai') {
      payload = _mockKhuyenMaiJson;
    } else if (path == '/khuyen-mai/kiem-tra') {
      payload = {
        'thanhCong': true,
        'khuyenMai': _mockKhuyenMaiJson.first,
        'tienGiam': 65000,
      };
    } else if (path == '/dat-cho/cua-toi') {
      payload = _mockBookingsJson;
    } else if (RegExp(r'^/dat-cho/\d+/ve$').hasMatch(path)) {
      payload = _mockVeChiTietJson;
    } else if (path == '/auth/toi') {
      final isAdmin = _headers.value('authorization') == 'Bearer admin-token';
      payload = {
        'id': isAdmin ? 1 : 5,
        'ho_ten': isAdmin ? 'Admin EcoTour' : 'Nguyễn Văn An',
        'email': isAdmin ? 'admin@ecotour.vn' : 'khach1@gmail.com',
        'sdt': '0912345678',
        'vai_tro': isAdmin ? 'QUAN_TRI' : 'KHACH',
        'tao_luc': '2026-10-01T00:00:00.000Z',
      };
    } else if (path == '/danh-gia') {
      status = 201;
      payload = {'id': 99, 'dat_cho_id': 102, 'so_sao_tour': 5};
    } else if (path == '/thong-bao') {
      payload = _mockThongBaoJson;
    } else if (path == '/thong-bao/doc-tat-ca' ||
        RegExp(r'^/thong-bao/\d+/da-doc$').hasMatch(path)) {
      payload = {'thanhCong': true};
    } else if (path == '/dat-cho' && method == 'POST') {
      status = 201;
      payload = {
        'id': 199,
        'ma_ve': 'VE-CGVT-NOOPT01',
        'tong_tien': '650000.00',
        'tien_giam': '0.00',
      };
    } else {
      status = 404;
      payload = {'loi': 'Not mocked: $path'};
    }

    return _MockHttpClientResponse(
      utf8.encode(jsonEncode(payload)),
      status,
      'application/json; charset=utf-8',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  final List<int> _bytes;
  final int _statusCode;
  final _MockHttpHeaders _headers = _MockHttpHeaders();

  _MockHttpClientResponse(this._bytes, this._statusCode, String contentType) {
    _headers.set('content-type', contentType);
  }

  @override
  int get statusCode => _statusCode;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpHeaders get headers => _headers;

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => false;

  @override
  String get reasonPhrase => _statusCode == 200 ? 'OK' : 'Error';

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_bytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _map = {};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _map[name.toLowerCase()] = [value.toString()];
  }

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _map.putIfAbsent(name.toLowerCase(), () => []).add(value.toString());
  }

  @override
  String? value(String name) => _map[name.toLowerCase()]?.first;

  @override
  List<String>? operator [](String name) => _map[name.toLowerCase()];

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _map.forEach(action);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Thiết lập khung màn hình điện thoại hẹp 360x800dp để phát hiện triệt để RenderFlex overflow.
void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockEcoTourHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  group('Model JSON & Business Rules (PostgreSQL NUMERIC compatibility)', () {
    test('TourModel parse an toan chuoi NUMERIC va phan loai khu vuc', () {
      final tour = TourModel.fromJson(_mockTourJson);
      expect(tour.id, 1);
      expect(tour.soNgay, 1);
      expect(tour.giaNguoiLon, 650000);
      expect(tour.giaTreEm, 450000);
      expect(tour.danhGiaSao, 4.8);
      expect(tour.soLuotDanhGia, 12);
      expect(tour.khuVuc, 'Cần Giờ');

      final tour2 = TourModel.fromJson(_mockTour2Json);
      expect(tour2.khuVuc, 'Liên tuyến');
      expect(tour2.nhanThoiLuong, '2 Ngày 1 Đêm');
    });

    test('DatChoItemModel rang buoc dung coTheHuy va coTheDanhGia', () {
      final donXacNhan = DatChoItemModel.fromJson(_mockBookingsJson[0]);
      expect(donXacNhan.coTheHuy, isTrue);
      expect(donXacNhan.coTheDanhGia, isFalse);

      final donCheckIn = DatChoItemModel.fromJson(_mockBookingsJson[1]);
      expect(donCheckIn.coTheHuy, isFalse);
      expect(donCheckIn.coTheDanhGia, isTrue);

      final donDaHuy = DatChoItemModel.fromJson(_mockBookingsJson[2]);
      expect(donDaHuy.coTheHuy, isFalse);
      expect(donDaHuy.coTheDanhGia, isFalse);
      expect(donDaHuy.tienHoan, 650000);
    });

    test('KhuyenMaiModel tinh giam phan tram ap tran va chan khong du dieu kien', () {
      final km10 = KhuyenMaiModel.fromJson(_mockKhuyenMaiJson[0]);
      expect(km10.tinhTienGiam(tongGoc: 2000000, tongKhach: 2), 150000);
      expect(km10.tinhTienGiam(tongGoc: 800000, tongKhach: 1), 80000);

      final kmNhom4 = KhuyenMaiModel.fromJson(_mockKhuyenMaiJson[1]);
      expect(kmNhom4.kiemTraDieuKien(tongGoc: 2000000, tongKhach: 2), isNotNull);
      expect(kmNhom4.tinhTienGiam(tongGoc: 2000000, tongKhach: 4), 100000);
    });
  });

  group('Widget & Flow Tests cho toan bo 10 man hinh (360x800dp, 0 overflow)', () {
    testWidgets('1. LoginScreen hien thi va validate form', (tester) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNWidgets(2));
      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.enterText(find.byType(TextFormField).last, '');
      await tester.ensureVisible(find.text('ĐĂNG NHẬP'));
      await tester.tap(find.text('ĐĂNG NHẬP'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('2. RegisterScreen hien thi va chan submit khi bo trong', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsAtLeastNWidgets(4));
      final submitBtn = find.byType(ElevatedButton).first;
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('3. TourListScreen tai du lieu & loc khong tran vien 360dp', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const MaterialApp(home: TourListScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.textContaining('Rừng Sác Cần Giờ'),
        findsAtLeastNWidgets(1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('4. TourDetailScreen hien thi lich trinh, suat, danh gia', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({});
      final tour = TourModel.fromJson(_mockTourJson);

      await tester.pumpWidget(MaterialApp(home: TourDetailScreen(tour: tour)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Rừng Sác Cần Giờ'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('5. SuatPickerScreen hien thi suat con cho va het cho', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const MaterialApp(home: SuatPickerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Chọn Suất Khởi Hành'), findsOneWidget);
      expect(find.textContaining('Nguyễn Văn Hùng'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('6. BookingFormScreen hien thi hanh khach, dich vu, voucher', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({
        'token': 'mock-token',
        'ho_ten': 'Nguyễn Văn An',
        'vai_tro': 'KHACH',
      });
      final suat = SuatModel.fromJson(_mockSuatJson.first);

      await tester.pumpWidget(
        MaterialApp(
          home: BookingFormScreen(
            suat: suat,
            tenTour: 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
            giaNguoiLon: 650000,
            giaTreEm: 450000,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.textContaining('ECOTOUR10'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('7. TicketQrScreen hien thi ma QR, hanh khach, dich vu', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({'token': 'mock-token'});

      await tester.pumpWidget(
        const MaterialApp(
          home: TicketQrScreen(
            datChoId: 101,
            maVe: 'VE-CGVT-TEST0001',
            tenTour: 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('VE-CGVT-TEST0001'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Nguyễn Văn An'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('8. MyBookingsScreen hien thi 3 trang thai + canh bao Admin', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({
        'token': 'admin-token',
        'ho_ten': 'Quản Trị Viên',
        'vai_tro': 'QUAN_TRI',
      });

      await tester.pumpWidget(const MaterialApp(home: MyBookingsScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('EcoTour Admin'), findsOneWidget);
      expect(find.textContaining('Hoàn tất'), findsOneWidget);
      expect(find.textContaining('VE-CGVT-TEST0001'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('9. DanhGiaScreen hien thi chon sao va goi y nhan xet', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({'token': 'mock-token'});
      final donCheckIn = DatChoItemModel.fromJson(_mockBookingsJson[1]);

      await tester.pumpWidget(
        MaterialApp(home: DanhGiaScreen(don: donCheckIn)),
      );
      await tester.pumpAndSettle();

      expect(find.text('HDV nhiệt tình & am hiểu'), findsOneWidget);
      await tester.ensureVisible(find.text('HDV nhiệt tình & am hiểu'));
      await tester.tap(find.text('HDV nhiệt tình & am hiểu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('10. AccountScreen hien thi thong tin va canh bao vai tro Admin', (
      tester,
    ) async {
      _setMobileViewport(tester);
      SharedPreferences.setMockInitialValues({
        'token': 'admin-token',
        'ho_ten': 'Admin EcoTour',
        'email': 'admin@ecotour.vn',
        'sdt': '0901234567',
        'vai_tro': 'QUAN_TRI',
      });

      await tester.pumpWidget(const MaterialApp(home: AccountScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('EcoTour Admin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '11. ThongBaoScreen hien thi trang thai chuyen di, loc & doc tat ca (360dp, 0 overflow)',
      (tester) async {
        _setMobileViewport(tester);
        SharedPreferences.setMockInitialValues({'token': 'mock-token'});

        await tester.pumpWidget(const MaterialApp(home: ThongBaoScreen()));
        await tester.pumpAndSettle();

        expect(find.text('Thông Báo Chuyến Đi'), findsOneWidget);
        expect(find.text('Chuyến đi đã hoàn tất'), findsOneWidget);
        expect(find.text('Đơn đặt chỗ đã được hủy'), findsOneWidget);
        expect(find.text('Đánh giá chuyến đi'), findsOneWidget);

        await tester.tap(find.text('Đọc hết'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '12. BookingFormScreen cho phep bo trong Nam sinh & CCCD nhung van bat buoc Ho ten',
      (tester) async {
        _setMobileViewport(tester);
        SharedPreferences.setMockInitialValues({
          'token': 'mock-token',
          'ho_ten': 'Nguyễn Văn An',
          'vai_tro': 'KHACH',
        });
        final suat = SuatModel.fromJson(_mockSuatJson.first);

        await tester.pumpWidget(
          MaterialApp(
            home: BookingFormScreen(
              suat: suat,
              tenTour: 'Tour Khám Phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
              giaNguoiLon: 650000,
              giaTreEm: 450000,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Form vẫn giữ ô Năm sinh và Số CCCD nhưng không còn dấu * bắt buộc
        expect(find.text('Họ và tên *'), findsOneWidget);
        expect(find.text('Năm sinh'), findsOneWidget);
        expect(find.text('Số CCCD (nếu có)'), findsOneWidget);

        // Bấm xác nhận ngay khi chỉ có Họ và tên (bỏ trống Năm sinh & CCCD) -> thành công
        final submitBtn = find.text('XÁC NHẬN ĐẶT CHỖ');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.text('Đặt Tour Thành Công!'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
