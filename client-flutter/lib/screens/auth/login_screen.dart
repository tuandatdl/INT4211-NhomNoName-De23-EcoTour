import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hoTenController = TextEditingController();
  final _sdtController = TextEditingController();
  final _emailController = TextEditingController(text: 'khach2@gmail.com');
  final _matKhauController = TextEditingController(text: '123456');

  bool _dangTai = false;
  bool _anMatKhau = true;
  bool _cheDoDangKy = false;

  Future<void> _xuLySubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _dangTai = true);

    try {
      if (_cheDoDangKy) {
        await ApiService.dangKy(
          hoTen: _hoTenController.text.trim(),
          email: _emailController.text.trim(),
          matKhau: _matKhauController.text,
          sdt: _sdtController.text.trim(),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký thành công! Đang tự động đăng nhập...'),
            backgroundColor: Colors.teal,
          ),
        );
      }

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
      _cheDoDangKy = false;
      _emailController.text = email;
      _matKhauController.text = '123456';
    });
  }

  @override
  void dispose() {
    _hoTenController.dispose();
    _sdtController.dispose();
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
                  Text(
                    _cheDoDangKy ? 'Đăng Ký Tài Khoản Khách' : 'Đăng Nhập Khách Du Lịch',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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

                  if (_cheDoDangKy) ...[
                    TextFormField(
                      controller: _hoTenController,
                      decoration: const InputDecoration(
                        labelText: 'Họ và tên đầy đủ',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Vui lòng nhập họ và tên'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _sdtController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại (tùy chọn)',
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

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
                        icon: Icon(_anMatKhau ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _anMatKhau = !_anMatKhau),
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
                          : Icon(_cheDoDangKy ? Icons.person_add : Icons.login),
                      label: Text(
                        _dangTai
                            ? 'ĐANG KẾT NỐI MÁY CHỦ...'
                            : (_cheDoDangKy ? 'ĐĂNG KÝ & ĐĂNG NHẬP' : 'ĐĂNG NHẬP'),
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
                        : () => setState(() => _cheDoDangKy = !_cheDoDangKy),
                    child: Text(
                      _cheDoDangKy
                          ? 'Đã có tài khoản? Quay lại Đăng nhập'
                          : 'Chưa có tài khoản? Đăng ký khách hàng mới',
                    ),
                  ),

                  if (!_cheDoDangKy) ...[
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
                          avatar: const Icon(Icons.account_circle, size: 16, color: Colors.teal),
                          label: const Text('khach1@gmail.com'),
                          onPressed: () => _dienTaiKhoanMau('khach1@gmail.com'),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.account_circle, size: 16, color: Colors.teal),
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
                          MaterialPageRoute(builder: (_) => const EcoTourHomeScreen()),
                        );
                      },
                      icon: const Icon(Icons.travel_explore),
                      label: const Text('Xem danh sách 15 Tour trước'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
