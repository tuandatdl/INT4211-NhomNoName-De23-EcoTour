import 'package:flutter/material.dart';

import '../../main.dart';
import '../../services/api_service.dart';
import '../../services/notification_permission_service.dart';
import '../../widgets/eco_widgets.dart';
import '../notification/thong_bao_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>
    with WidgetsBindingObserver {
  bool _dangTai = true;
  bool _daDangNhap = false;
  String _hoTen = '';
  String _email = '';
  String _sdt = '';
  String _vaiTro = 'KHACH';
  String _taoLuc = '';
  int _tongDon = 0;
  int _soThongBaoChuaDoc = 0;
  TrangThaiQuyenThongBao? _quyenThongBao;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _taiThongTinTaiKhoan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _capNhatQuyenThongBao();
    }
  }

  Future<void> _capNhatQuyenThongBao() async {
    final trangThai = await NotificationPermissionService.layTrangThai();
    if (!mounted) return;
    setState(() {
      _quyenThongBao = trangThai;
    });
  }

  Future<void> _taiThongTinTaiKhoan() async {
    final loggedIn = await ApiService.daDangNhap();
    if (loggedIn) {
      try {
        await ApiService.dongBoThongTinToi();
      } catch (_) {
        // Fallback giữ thông tin cache nếu mạng chậm/Render đang ngủ
      }
      try {
        final dsDon = await ApiService.layDonDatChoCuaToi();
        _tongDon = dsDon.length;
      } catch (_) {}
      _soThongBaoChuaDoc = await ApiService.laySoThongBaoChuaDoc();
    } else {
      _soThongBaoChuaDoc = 0;
    }

    final hoTen = await ApiService.layTenNguoiDung();
    final email = await ApiService.layEmailNguoiDung();
    final sdt = await ApiService.laySdtNguoiDung();
    final vaiTro = await ApiService.layVaiTroNguoiDung();
    final taoLuc = await ApiService.layNgayThamGiaNguoiDung();

    if (!mounted) return;
    setState(() {
      _daDangNhap = loggedIn;
      _hoTen = hoTen;
      _email = email;
      _sdt = sdt;
      _vaiTro = vaiTro;
      _taoLuc = taoLuc;
      _dangTai = false;
    });
    _capNhatQuyenThongBao();
  }

  Future<void> _moChinhSuaThongTin() async {
    final daCapNhat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ThongTinCaNhanScreen(
          hoTenBanDau: _hoTen,
          emailBanDau: _email,
          sdtBanDau: _sdt,
          vaiTro: _vaiTro,
          taoLuc: _taoLuc,
        ),
      ),
    );
    if (!mounted) return;
    if (daCapNhat == true) {
      _taiThongTinTaiKhoan();
    }
  }

  Future<void> _moDoiMatKhau() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const DoiMatKhauScreen()),
    );
  }

  Future<void> _xuLyDangXuat() async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất tài khoản?'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi thiết bị này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ở lại'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (xacNhan != true) return;

    await ApiService.dangXuat();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String _nhanVaiTro(String vaiTro) {
    switch (vaiTro) {
      case 'KHACH':
        return 'Khách du lịch';
      case 'DIEU_HANH':
        return 'Điều hành viên';
      case 'QUAN_TRI':
        return 'Quản trị viên';
      default:
        return vaiTro;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài Khoản'),
        actions: [
          if (_daDangNhap)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Đồng bộ thông tin tài khoản',
              onPressed: () {
                setState(() => _dangTai = true);
                _taiThongTinTaiKhoan();
              },
            ),
        ],
      ),
      body: _dangTai
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _taiThongTinTaiKhoan,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thẻ hồ sơ người dùng với nền Gradient sinh thái
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00695C), Color(0xFF00897B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            child: Icon(
                              _daDangNhap ? Icons.person : Icons.person_outline,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _daDangNhap
                                ? (_hoTen.isNotEmpty
                                      ? _hoTen
                                      : 'Khách du lịch EcoTour')
                                : 'Bạn đang duyệt ở chế độ Khách',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          if (_daDangNhap) ...[
                            Text(
                              _email.isNotEmpty ? _email : 'Đã xác thực JWT',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            if (_sdt.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'SĐT: $_sdt',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _nhanVaiTro(_vaiTro),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$_tongDon đơn đặt chỗ',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ] else
                            Text(
                              'Đăng nhập hoặc đăng ký để đặt chỗ, xem vé QR và gửi đánh giá.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_daDangNhap && _vaiTro != 'KHACH') ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.amber.shade400),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.admin_panel_settings_outlined,
                              color: Colors.amber.shade900,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Bạn đang đăng nhập bằng tài khoản Quản trị/Điều hành trên App Khách hàng. Để quản lý Tour, duyệt tất cả đơn đặt chỗ, quét QR điểm danh và xem biểu đồ doanh thu, vui lòng mở ứng dụng EcoTour Admin (admin-android).',
                                style: TextStyle(
                                  color: Colors.amber.shade900,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_daDangNhap) ...[
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.manage_accounts_outlined,
                                color: Colors.teal,
                              ),
                              title: const Text('Thông tin cá nhân'),
                              subtitle: Text(
                                'Chỉnh sửa tên, SĐT${_sdt.isNotEmpty ? " ($_sdt)" : ""}, email',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _moChinhSuaThongTin,
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.lock_reset_outlined,
                                color: Colors.teal,
                              ),
                              title: const Text('Đổi mật khẩu'),
                              subtitle: const Text(
                                'Cập nhật mật khẩu bảo vệ tài khoản',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _moDoiMatKhau,
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: Icon(
                                (_quyenThongBao != null &&
                                        (!_quyenThongBao!.enabled ||
                                            !_quyenThongBao!.permissionGranted))
                                    ? Icons.notifications_off_outlined
                                    : Icons.notifications_active_outlined,
                                color:
                                    (_quyenThongBao != null &&
                                        (!_quyenThongBao!.enabled ||
                                            !_quyenThongBao!.permissionGranted))
                                    ? Colors.orange.shade800
                                    : Colors.teal,
                              ),
                              title: const Text('Thông báo chuyến đi'),
                              subtitle: Text(
                                (_quyenThongBao != null &&
                                        (!_quyenThongBao!.enabled ||
                                            !_quyenThongBao!.permissionGranted))
                                    ? 'Quyền thông báo thiết bị đang tắt • Bấm để bật'
                                    : (_soThongBaoChuaDoc > 0
                                          ? 'Bạn có $_soThongBaoChuaDoc cập nhật chưa đọc'
                                          : 'Theo dõi trạng thái đặt chỗ, hoàn tất, hủy vé'),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_soThongBaoChuaDoc > 0)
                                    Container(
                                      margin: const EdgeInsets.only(right: 6),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '$_soThongBaoChuaDoc',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ThongBaoScreen(),
                                  ),
                                );
                                if (mounted) _taiThongTinTaiKhoan();
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.airplane_ticket_outlined,
                                color: Colors.teal,
                              ),
                              title: const Text('Vé & Lịch sử đặt chỗ của tôi'),
                              subtitle: Text('Hiện có $_tongDon đơn đã đặt'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const EcoTourHomeScreen(initialIndex: 1),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            const ListTile(
                              leading: Icon(
                                Icons.support_agent,
                                color: Colors.teal,
                              ),
                              title: Text('Tổng đài hỗ trợ sinh thái 24/7'),
                              subtitle: Text('Hotline: 1900 2323 (Cần Giờ – Vũng Tàu)'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    const ChinhSachHoanHuyBox(),
                    const SizedBox(height: 18),

                    if (_daDangNhap)
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _xuLyDangXuat,
                          icon: const Icon(Icons.logout),
                          label: const Text(
                            'ĐĂNG XUẤT',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      )
                    else ...[
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.login),
                          label: const Text(
                            'ĐĂNG NHẬP TÀI KHOẢN',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('ĐĂNG KÝ KHÁCH HÀNG MỚI'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.teal,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const Text(
                      'Đề tài 23 — EcoTour Cần Giờ – Vũng Tàu\nNhóm thực hiện: Nhóm NoName (INT4211)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
