import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _dangTai = true;
  bool _daDangNhap = false;
  String _hoTen = '';
  String _email = '';
  String _vaiTro = 'KHACH';

  @override
  void initState() {
    super.initState();
    _taiThongTinTaiKhoan();
  }

  Future<void> _taiThongTinTaiKhoan() async {
    final loggedIn = await ApiService.daDangNhap();
    final hoTen = await ApiService.layTenNguoiDung();
    final email = await ApiService.layEmailNguoiDung();
    final vaiTro = await ApiService.layVaiTroNguoiDung();

    if (!mounted) return;
    setState(() {
      _daDangNhap = loggedIn;
      _hoTen = hoTen;
      _email = email;
      _vaiTro = vaiTro;
      _dangTai = false;
    });
  }

  Future<void> _xuLyDangXuat() async {
    await ApiService.dangXuat();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài Khoản - NhomNoName'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _dangTai
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.teal.shade50,
                            child: Icon(
                              _daDangNhap ? Icons.person : Icons.person_outline,
                              size: 40,
                              color: Colors.teal,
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
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (_daDangNhap) ...[
                            const SizedBox(height: 6),
                            Text(
                              _email.isNotEmpty ? _email : 'Đã xác thực JWT',
                              style: const TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 8),
                            Chip(
                              label: Text('Vai trò: $_vaiTro'),
                              backgroundColor: Colors.teal.shade50,
                              labelStyle: TextStyle(
                                color: Colors.teal.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 6),
                            const Text(
                              'Đăng nhập hoặc đăng ký để đặt chỗ, xem vé QR và gửi đánh giá.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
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
                          backgroundColor: Colors.teal,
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
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Đề tài 23 — EcoTour Cần Giờ – Vũng Tàu\nNhóm thực hiện: Nhóm NoName (INT4211)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black45),
                  ),
                ],
              ),
            ),
    );
  }
}
