import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';

class ThongTinCaNhanScreen extends StatefulWidget {
  final String hoTenBanDau;
  final String emailBanDau;
  final String sdtBanDau;
  final String vaiTro;
  final String taoLuc;

  const ThongTinCaNhanScreen({
    super.key,
    required this.hoTenBanDau,
    required this.emailBanDau,
    required this.sdtBanDau,
    required this.vaiTro,
    required this.taoLuc,
  });

  @override
  State<ThongTinCaNhanScreen> createState() => _ThongTinCaNhanScreenState();
}

class _ThongTinCaNhanScreenState extends State<ThongTinCaNhanScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _hoTenCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _sdtCtrl;
  bool _dangLuu = false;

  @override
  void initState() {
    super.initState();
    _hoTenCtrl = TextEditingController(text: widget.hoTenBanDau);
    _emailCtrl = TextEditingController(text: widget.emailBanDau);
    _sdtCtrl = TextEditingController(text: widget.sdtBanDau);
  }

  @override
  void dispose() {
    _hoTenCtrl.dispose();
    _emailCtrl.dispose();
    _sdtCtrl.dispose();
    super.dispose();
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

  Future<void> _luuThongTin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _dangLuu = true);
    try {
      await ApiService.capNhatThongTinCaNhan(
        hoTen: _hoTenCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        sdt: _sdtCtrl.text.trim(),
      );

      if (!mounted) return;
      setState(() => _dangLuu = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật thông tin cá nhân thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangLuu = false);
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
    final ngayThamGia = widget.taoLuc.isNotEmpty
        ? ngayHienThi(widget.taoLuc)
        : 'Đang đồng bộ';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông Tin Cá Nhân'),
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
                icon: Icons.manage_accounts_outlined,
                title: 'Chỉnh sửa hồ sơ cá nhân',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _hoTenCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 2) {
                            return 'Họ và tên phải có ít nhất 2 ký tự';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email *',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          final text = (v ?? '').trim();
                          if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
                            return 'Vui lòng nhập địa chỉ email hợp lệ';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _sdtCtrl,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            _dangLuu ? null : _luuThongTin(),
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          hintText: 'Ví dụ: 0901234567',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          final text = (v ?? '').trim().replaceAll(RegExp(r'[\s.-]'), '');
                          if (text.isNotEmpty &&
                              !RegExp(r'^(0|\+84)[0-9]{9}$').hasMatch(text)) {
                            return 'SĐT phải gồm 10 số bắt đầu bằng 0 hoặc +84';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const EcoSectionHeader(
                icon: Icons.verified_user_outlined,
                title: 'Thông tin hệ thống',
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.badge_outlined,
                        color: Colors.teal,
                      ),
                      title: const Text('Vai trò tài khoản'),
                      trailing: Chip(
                        label: Text(_nhanVaiTro(widget.vaiTro)),
                        backgroundColor: Colors.teal.shade50,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.calendar_today_outlined,
                        color: Colors.teal,
                      ),
                      title: const Text('Ngày tham gia'),
                      trailing: Text(
                        ngayThamGia,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _dangLuu ? null : _luuThongTin,
                  icon: _dangLuu
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _dangLuu ? 'ĐANG LƯU THAY ĐỔI...' : 'LƯU THÔNG TIN',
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
