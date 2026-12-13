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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _kiemTraPhienCu());
  }

  Future<void> _kiemTraPhienCu() async {
    try {
      final daDangNhap = await ApiService.daDangNhap();
      if (!mounted || !daDangNhap) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EcoTourHomeScreen()),
      );
    } catch (_) {
      // Bỏ qua trong môi trường test widget hoặc khi chưa có SharedPreferences
    }
  }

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
        title: const Text('EcoTour Cần Giờ – Vũng Tàu'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banner chào mừng sinh thái với dải màu Gradient
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF00897B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 78,
                            height: 78,
                            color: Colors.white.withValues(alpha: 0.18),
                            child: const Icon(
                              Icons.eco,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Đăng Nhập Khách Du Lịch',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hệ thống đặt tour sinh thái Cần Giờ – Vũng Tàu (Đề 23)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thẻ Form đăng nhập nổi bật
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: (v) => (v == null || !v.contains('@'))
                                    ? 'Vui lòng nhập email hợp lệ'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _matKhauController,
                                obscureText: _anMatKhau,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) =>
                                    _dangTai ? null : _xuLySubmit(),
                                decoration: InputDecoration(
                                  labelText: 'Mật khẩu',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _anMatKhau
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () =>
                                        setState(() => _anMatKhau = !_anMatKhau),
                                  ),
                                ),
                                validator: (v) => (v == null || v.length < 6)
                                    ? 'Mật khẩu phải từ 6 ký tự trở lên'
                                    : null,
                              ),
                              const SizedBox(height: 18),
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
                                    _dangTai
                                        ? 'ĐANG KẾT NỐI MÁY CHỦ...'
                                        : 'ĐĂNG NHẬP',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00796B),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _dangTai
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterScreen(),
                                          ),
                                        );
                                      },
                                child: const Text(
                                  'Chưa có tài khoản? Đăng ký khách hàng mới',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EcoTourHomeScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.travel_explore),
                        label: const Text('Khám phá các tuyến Tour trước'),
                      ),
                    ),

                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.teal.shade100),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Chọn nhanh tài khoản mẫu để kiểm thử:',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: [
                              ActionChip(
                                avatar: const Icon(
                                  Icons.account_circle,
                                  size: 16,
                                  color: Colors.teal,
                                ),
                                label: const Text('khach1@gmail.com'),
                                onPressed: () =>
                                    _dienTaiKhoanMau('khach1@gmail.com'),
                              ),
                              ActionChip(
                                avatar: const Icon(
                                  Icons.account_circle,
                                  size: 16,
                                  color: Colors.teal,
                                ),
                                label: const Text(
                                  'khach2@gmail.com (Bùi Quang Duy)',
                                ),
                                onPressed: () =>
                                    _dienTaiKhoanMau('khach2@gmail.com'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
