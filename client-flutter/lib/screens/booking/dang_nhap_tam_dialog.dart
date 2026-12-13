import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../auth/register_screen.dart';

/// Hộp thoại đăng nhập nhanh khi phiên hết hạn hoặc khách đặt chỗ ở chế độ Khách.
/// Trả về true nếu đăng nhập thành công.
Future<bool> hienHopThoaiDangNhapTam(BuildContext context) async {
  final ketQua = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DangNhapTamDialog(),
  );
  return ketQua == true;
}

class _DangNhapTamDialog extends StatefulWidget {
  const _DangNhapTamDialog();

  @override
  State<_DangNhapTamDialog> createState() => _DangNhapTamDialogState();
}

class _DangNhapTamDialogState extends State<_DangNhapTamDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'khach2@gmail.com');
  final _matKhauCtrl = TextEditingController();
  bool _dangGui = false;
  bool _anMatKhau = true;
  String? _loi;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _matKhauCtrl.dispose();
    super.dispose();
  }

  Future<void> _dangNhap() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _dangGui = true;
      _loi = null;
    });
    try {
      await ApiService.dangNhap(_emailCtrl.text.trim(), _matKhauCtrl.text);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dangGui = false;
        _loi = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.lock_person_outlined, color: Colors.teal),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Đăng nhập để tiếp tục',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _matKhauCtrl,
                obscureText: _anMatKhau,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _dangGui ? null : _dangNhap(),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _anMatKhau ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _anMatKhau = !_anMatKhau),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.length < 6)
                        ? 'Mật khẩu phải từ 6 ký tự trở lên'
                        : null,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Mẫu: khach1', style: TextStyle(fontSize: 12)),
                    onPressed: () {
                      setState(() {
                        _emailCtrl.text = 'khach1@gmail.com';
                        _matKhauCtrl.text = '123456';
                      });
                    },
                  ),
                  ActionChip(
                    label: const Text('Mẫu: khach2', style: TextStyle(fontSize: 12)),
                    onPressed: () {
                      setState(() {
                        _emailCtrl.text = 'khach2@gmail.com';
                        _matKhauCtrl.text = '123456';
                      });
                    },
                  ),
                ],
              ),
              if (_loi != null) ...[
                const SizedBox(height: 8),
                Text(
                  _loi!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ],
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _dangGui
                      ? null
                      : () {
                          Navigator.pop(context, false);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Chưa có tài khoản? Đăng ký mới'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _dangGui ? null : () => Navigator.pop(context, false),
          child: const Text('Để sau'),
        ),
        ElevatedButton(
          onPressed: _dangGui ? null : _dangNhap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
          ),
          child: _dangGui
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Đăng nhập'),
        ),
      ],
    );
  }
}
