import 'package:flutter/material.dart';

import '../../main.dart';
import '../../services/api_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'khach2@gmail.com');
  final _matKhauController = TextEditingController(text: '123456');

  bool _dangTai = false;
  bool _anMatKhau = true;

  Future<void> _xuLySubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _dangTai = true);

    try {
      await ApiService.dangNhap(
        _emailController.text.trim(),
        _matKhauController.text,
      );

      if (!mounted) return;
      setState(() => _dangTai = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng nhập thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EcoTourHomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangTai = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _dienTaiKhoanMau(String email) {
    setState(() {
      _emailController.text = email;
      _matKhauController.text = '123456';
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _matKhauController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoTour Cần Giờ Vũng Tàu - NhomNoName'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.eco, size: 68, color: Colors.teal),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng Nhập Khách Du Lịch',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Hệ thống đặt tour sinh thái Cần Giờ – Vũng Tàu (Đề 23)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Vui lòng nhập email hợp lệ'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _matKhauController,
                    obscureText: _anMatKhau,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _anMatKhau ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _anMatKhau = !_anMatKhau),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Mật khẩu phải từ 6 ký tự trở lên'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _dangTai ? null : _xuLySubmit,
                      icon: _dangTai
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.login),
                      label: Text(
                        _dangTai ? 'ĐANG KẾT NỐI MÁY CHỦ...' : 'ĐĂNG NHẬP',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _dangTai
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                    child: const Text(
                      'Chưa có tài khoản? Đăng ký khách hàng mới',
                    ),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Chọn nhanh tài khoản mẫu để kiểm thử:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ActionChip(
                        avatar: const Icon(
                          Icons.account_circle,
                          size: 16,
                          color: Colors.teal,
                        ),
                        label: const Text('khach1@gmail.com'),
                        onPressed: () => _dienTaiKhoanMau('khach1@gmail.com'),
                      ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.account_circle,
                          size: 16,
                          color: Colors.teal,
                        ),
                        label: const Text('khach2@gmail.com (Bùi Quang Duy)'),
                        onPressed: () => _dienTaiKhoanMau('khach2@gmail.com'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EcoTourHomeScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Xem danh sách 15 Tour trước'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
