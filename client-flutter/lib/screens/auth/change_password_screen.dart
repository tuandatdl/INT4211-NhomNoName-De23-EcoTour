import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../../widgets/eco_widgets.dart';

class DoiMatKhauScreen extends StatefulWidget {
  const DoiMatKhauScreen({super.key});

  @override
  State<DoiMatKhauScreen> createState() => _DoiMatKhauScreenState();
}

class _DoiMatKhauScreenState extends State<DoiMatKhauScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cuCtrl = TextEditingController();
  final _moiCtrl = TextEditingController();
  final _xacNhanCtrl = TextEditingController();

  bool _anCu = true;
  bool _anMoi = true;
  bool _anXacNhan = true;
  bool _dangGui = false;

  @override
  void dispose() {
    _cuCtrl.dispose();
    _moiCtrl.dispose();
    _xacNhanCtrl.dispose();
    super.dispose();
  }

  Future<void> _xuLyDoiMatKhau() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _dangGui = true);
    try {
      await ApiService.doiMatKhau(
        matKhauCu: _cuCtrl.text,
        matKhauMoi: _moiCtrl.text,
      );

      if (!mounted) return;
      setState(() => _dangGui = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đổi mật khẩu thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangGui = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đổi Mật Khẩu'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EcoSectionHeader(
                icon: Icons.lock_reset_outlined,
                title: 'Cập nhật mật khẩu bảo mật',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _cuCtrl,
                        obscureText: _anCu,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu hiện tại *',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _anCu ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () => setState(() => _anCu = !_anCu),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Vui lòng nhập mật khẩu hiện tại'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _moiCtrl,
                        obscureText: _anMoi,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu mới *',
                          helperText:
                              'Tối thiểu 8 ký tự: chữ hoa, chữ thường, số & ký tự đặc biệt',
                          helperMaxLines: 2,
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _anMoi ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () => setState(() => _anMoi = !_anMoi),
                          ),
                        ),
                        validator: (v) {
                          final loi = kiemTraMatKhauManh(
                            v,
                            nhan: 'Mật khẩu mới',
                          );
                          if (loi != null) return loi;
                          if (v == _cuCtrl.text) {
                            return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _xacNhanCtrl,
                        obscureText: _anXacNhan,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            _dangGui ? null : _xuLyDoiMatKhau(),
                        decoration: InputDecoration(
                          labelText: 'Nhập lại mật khẩu mới *',
                          prefixIcon: const Icon(Icons.check_circle_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _anXacNhan
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () =>
                                setState(() => _anXacNhan = !_anXacNhan),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v != _moiCtrl.text) {
                            return 'Mật khẩu nhập lại không khớp';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.shade100),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, size: 18, color: Colors.teal),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mật khẩu mới được mã hóa an toàn trên máy chủ và áp dụng ngay cho lần đăng nhập tiếp theo.',
                        style: TextStyle(fontSize: 12.5, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _dangGui ? null : _xuLyDoiMatKhau,
                  icon: _dangGui
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.lock_reset),
                  label: Text(
                    _dangGui ? 'ĐANG CẬP NHẬT...' : 'CẬP NHẬT MẬT KHẨU',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
