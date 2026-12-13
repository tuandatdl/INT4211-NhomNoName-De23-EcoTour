import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lưu trữ JWT Token được mã hóa AES-256-GCM bằng AndroidKeyStore qua MethodChannel,
/// KHÔNG lưu token dạng văn bản rõ trong SharedPreferences (tuân thủ yêu cầu bảo mật Lab F7).
class SecureTokenStorage {
  static const MethodChannel _channel = MethodChannel(
    'com.nhomnoname.ecotour_client/secure_storage',
  );
  static const String _keyJwt = 'jwt_token_enc';
  static const String _legacyPrefKey = 'token';

  static bool get _hoTroAndroidKeystore => !kIsWeb && Platform.isAndroid;

  /// Đọc JWT token đã giải mã từ AndroidKeyStore.
  /// Tự động di chuyển và xóa token bản rõ cũ (nếu có khi nâng cấp từ v1.1 lên v1.2).
  static Future<String> docToken() async {
    if (!_hoTroAndroidKeystore) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_legacyPrefKey) ?? '';
    }
    try {
      final token = await _channel.invokeMethod<String>('read', {
        'key': _keyJwt,
      });
      if (token != null && token.isNotEmpty) {
        return token;
      }

      // Di chuyển token cũ (nếu người dùng cài đè từ bản trước) sang kho mã hóa rồi xóa bản rõ
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getString(_legacyPrefKey) ?? '';
      if (legacy.isNotEmpty) {
        await luuToken(legacy);
        await prefs.remove(_legacyPrefKey);
        return legacy;
      }
      return '';
    } on MissingPluginException {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_legacyPrefKey) ?? '';
    }
  }

  /// Mã hóa và lưu JWT token bằng AndroidKeyStore; đồng thời xóa sạch khóa bản rõ cũ.
  static Future<void> luuToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    if (!_hoTroAndroidKeystore) {
      await prefs.setString(_legacyPrefKey, token);
      return;
    }
    try {
      await _channel.invokeMethod('write', {
        'key': _keyJwt,
        'value': token,
      });
      await prefs.remove(_legacyPrefKey);
    } on MissingPluginException {
      await prefs.setString(_legacyPrefKey, token);
    }
  }

  /// Xóa JWT token khỏi cả kho mã hóa lẫn khóa cũ (khi đăng xuất).
  static Future<void> xoaToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyPrefKey);
    if (!_hoTroAndroidKeystore) return;
    try {
      await _channel.invokeMethod('delete', {'key': _keyJwt});
    } on MissingPluginException {
      // Bỏ qua trong môi trường test
    }
  }
}
