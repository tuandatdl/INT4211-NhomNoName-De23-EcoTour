import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/tour_model.dart';

class ApiService {
  static const String baseUrl =
      'https://ecotour-nhomnoname.onrender.com';

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decodeJsonMap(http.Response response) {
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{};
  }

  // POST /auth/dang-nhap

  static Future<Map<String, dynamic>> dangNhap(
      String email,
      String matKhau,
      ) async {
    final uri = Uri.parse('$baseUrl/auth/dang-nhap');

    try {
      final response = await http
          .post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'matKhau': matKhau,
        }),
      )
          .timeout(const Duration(seconds: 90));

      final bodyText = utf8.decode(response.bodyBytes);

      print('========== KIEM TRA API DANG NHAP ==========');
      print('HTTP STATUS: ${response.statusCode}');
      print('CONTENT TYPE: ${response.headers['content-type']}');
      print('RESPONSE BODY:');
      print(
        bodyText.length > 1000
            ? bodyText.substring(0, 1000)
            : bodyText,
      );
      print('============================================');

      // Chuyển phản hồi JSON thành Map
      final decoded = jsonDecode(bodyText);

      if (decoded is! Map) {
        throw const FormatException('Phản hồi không phải JSON dạng Object');
      }

      final data = Map<String, dynamic>.from(decoded);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        final token = data['token']?.toString() ?? '';
        if (token.isNotEmpty) {
          await prefs.setString('token', token);
        }

        final nguoiDung = data['nguoiDung'];

        if (nguoiDung is Map) {
          await prefs.setString(
            'vai_tro',
            nguoiDung['vaiTro']?.toString() ?? 'KHACH',
          );

          await prefs.setString(
            'ho_ten',
            nguoiDung['hoTen']?.toString() ?? '',
          );
        }

        return {'thanhCong': true, 'data': data};
      }

      return {
        'thanhCong': false,
        'loi': data['loi']?.toString() ??
            data['message']?.toString() ??
            'Đăng nhập thất bại. HTTP ${response.statusCode}',
      };
    } on FormatException {
      return {
        'thanhCong': false,
        'loi': 'Máy chủ trả về dữ liệu không đúng định dạng JSON.',
      };
    } catch (error) {
      return {
        'thanhCong': false,
        'loi': 'Lỗi kết nối máy chủ: $error',
      };
    }
  }


  // POST /auth/dang-ky
  static Future<Map<String, dynamic>> dangKy({
    required String email,
    required String matKhau,
    required String hoTen,
    String? sdt,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/dang-ky');

    try {
      final response = await http
          .post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'matKhau': matKhau,
          'hoTen': hoTen,
          'sdt': sdt,
        }),
      )
          .timeout(const Duration(seconds: 90));

      final data = _decodeJsonMap(response);

      if (response.statusCode == 201) {
        return {'thanhCong': true, 'data': data};
      }

      return {
        'thanhCong': false,
        'loi': data['loi']?.toString() ?? 'Đăng ký thất bại',
      };
    } on FormatException {
      return {
        'thanhCong': false,
        'loi': 'Máy chủ trả về dữ liệu không đúng định dạng.',
      };
    } catch (error) {
      return {
        'thanhCong': false,
        'loi': 'Lỗi kết nối máy chủ: $error',
      };
    }
  }

  // GET /tour
  static Future<List<TourModel>> layDanhSachTour({
    String? diemDen,
    int? giaTu,
    int? giaDen,
  }) async {
    final queryParams = <String, String>{};

    if (diemDen != null && diemDen.trim().isNotEmpty) {
      queryParams['diemDen'] = diemDen.trim();
    }
    if (giaTu != null) {
      queryParams['giaTu'] = giaTu.toString();
    }
    if (giaDen != null) {
      queryParams['giaDen'] = giaDen.toString();
    }

    final uri = Uri.parse('$baseUrl/tour').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final response = await http
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 90));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi tải danh sách tour: HTTP ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException(
        'Dữ liệu danh sách tour từ máy chủ không hợp lệ.',
      );
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) => TourModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }
}
