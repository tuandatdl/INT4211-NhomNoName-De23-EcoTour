import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking_model.dart';

class TrangThaiQuyenThongBao {
  final bool supported;
  final bool enabled;
  final bool permissionGranted;
  final bool canRequest;

  const TrangThaiQuyenThongBao({
    required this.supported,
    required this.enabled,
    required this.permissionGranted,
    required this.canRequest,
  });
}

/// Quản lý quyền thông báo Android 13+ (POST_NOTIFICATIONS), điều hướng Cài đặt
/// và đẩy thông báo hệ thống ra thanh trạng thái Android ngoài ứng dụng.
class NotificationPermissionService {
  static const MethodChannel _channel = MethodChannel(
    'com.nhomnoname.ecotour_client/notifications',
  );
  static const String _prefAskedKey = 'da_hoi_quyen_thong_bao_v1';
  static const String _prefSentIdsKey = 'da_gui_tb_he_thong_ids_v1';
  static bool _dangDongBo = false;

  @visibleForTesting
  static bool boQuaKiemTraNenTang = false;

  static bool get hoTroAndroid =>
      boQuaKiemTraNenTang || (!kIsWeb && Platform.isAndroid);

  static Future<TrangThaiQuyenThongBao?> layTrangThai() async {
    if (!hoTroAndroid) return null;
    try {
      final raw = await _channel.invokeMethod<dynamic>('getStatus');
      if (raw is Map) {
        return TrangThaiQuyenThongBao(
          supported: raw['supported'] == true,
          enabled: raw['enabled'] == true,
          permissionGranted: raw['permissionGranted'] == true,
          canRequest: raw['canRequest'] == true,
        );
      }
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Tự động xin quyền thông báo một lần đầu tiên khi người dùng vào ứng dụng trên Android 13+.
  static Future<void> yeuCauQuyenNeuChuaHoi() async {
    try {
      final status = await layTrangThai();
      if (status == null || !status.supported || status.permissionGranted) {
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_prefAskedKey) == true) return;
      await prefs.setBool(_prefAskedKey, true);
      if (status.canRequest) {
        await _channel.invokeMethod<bool>('requestPermission');
      }
    } catch (_) {}
  }

  /// Yêu cầu cấp quyền thông báo hoặc mở trang Cài đặt Thông báo của ứng dụng nếu người dùng đã tắt trước đó.
  static Future<TrangThaiQuyenThongBao?> batHoacMoCaiDat() async {
    try {
      final before = await layTrangThai();
      if (before == null) return null;
      if (before.enabled && before.permissionGranted) return before;

      if (before.canRequest) {
        final granted =
            await _channel.invokeMethod<bool>('requestPermission') ?? false;
        final after = await layTrangThai();
        if (granted && after != null && after.enabled) {
          return after;
        }
      }
      await _channel.invokeMethod<bool>('openSettings');
      return await layTrangThai();
    } catch (_) {
      return null;
    }
  }

  static Future<void> moCaiDatHeThong() async {
    if (!hoTroAndroid) return;
    try {
      await _channel.invokeMethod<bool>('openSettings');
    } catch (_) {}
  }

  /// Hiển thị 1 thông báo Android ra thanh trạng thái / khay thông báo ngoài ứng dụng.
  static Future<bool> hienThiThongBaoHeThong({
    required int id,
    required String tieuDe,
    required String noiDung,
  }) async {
    if (!hoTroAndroid) return false;
    if (tieuDe.trim().isEmpty || noiDung.trim().isEmpty) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('showNotification', {
        'id': id,
        'title': tieuDe,
        'body': noiDung,
      });
      return ok == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Đồng bộ các thông báo chưa đọc mới nhất từ backend ra thanh thông báo hệ thống (chống trùng lặp).
  static Future<void> dongBoThongBaoRaHeThong(List<ThongBaoModel> ds) async {
    if (!hoTroAndroid || ds.isEmpty || _dangDongBo) return;
    _dangDongBo = true;
    try {
      final status = await layTrangThai();
      if (status == null || !status.enabled || !status.permissionGranted) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final daGui = (prefs.getStringList(_prefSentIdsKey) ?? []).toList();
      final daGuiSet = daGui.toSet();
      final lanDau = daGui.isEmpty;

      final chuaGui = ds
          .where((tb) => !tb.daDoc && !daGuiSet.contains('${tb.id}_${tb.loai}'))
          .toList();
      if (chuaGui.isEmpty) return;

      final gioiHan = lanDau ? 2 : 5;
      final canHienThi = chuaGui.take(gioiHan).toList();

      // Hiển thị từ cũ đến mới trong lô để thông báo mới nhất nằm trên cùng khay thông báo
      for (final tb in canHienThi.reversed) {
        await hienThiThongBaoHeThong(
          id: tb.id,
          tieuDe: tb.tieuDe,
          noiDung: tb.noiDung,
        );
      }

      // Đánh dấu tất cả thông báo chưa đọc hiện có là đã xử lý để tránh gửi lại thông báo cũ
      for (final tb in chuaGui) {
        final key = '${tb.id}_${tb.loai}';
        if (daGuiSet.add(key)) {
          daGui.add(key);
        }
      }
      final luuLai = daGui.length > 120
          ? daGui.sublist(daGui.length - 120)
          : daGui;
      await prefs.setStringList(_prefSentIdsKey, luuLai);
    } catch (_) {
    } finally {
      _dangDongBo = false;
    }
  }
}
