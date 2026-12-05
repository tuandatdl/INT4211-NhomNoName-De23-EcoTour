import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';

class DanhGiaScreen extends StatefulWidget {
  final DatChoItemModel don;

  const DanhGiaScreen({super.key, required this.don});

  @override
  State<DanhGiaScreen> createState() => _DanhGiaScreenState();
}

class _DanhGiaScreenState extends State<DanhGiaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noiDungController = TextEditingController();
  int _soSaoTour = 5;
  int _soSaoHdv = 5;
  bool _dangGui = false;

  Future<void> _guiDanhGia() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _dangGui = true);
    try {
      await ApiService.guiDanhGia(
        datChoId: widget.don.id,
        soSaoTour: _soSaoTour,
        soSaoHdv: _soSaoHdv,
        noiDung: _noiDungController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _dangGui = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cảm ơn bạn đã đánh giá $_soSaoTour sao cho chuyến đi ${widget.don.maVe}!',
          ),
          backgroundColor: Colors.teal,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangGui = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể gửi đánh giá: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _noiDungController.dispose();
    super.dispose();
  }

  Widget _hangChonSao({
    required String tieuDe,
    required int giaTri,
    required ValueChanged<int> onChon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tieuDe,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (i) {
            final sao = i + 1;
            return IconButton(
              onPressed: _dangGui ? null : () => onChon(sao),
              icon: Icon(
                sao <= giaTri ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final don = widget.don;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đánh Giá Chuyến Đi - NhomNoName'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        don.tenTour,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mã vé: ${don.maVe} • Ngày đi: ${ngayHienThi(don.ngayDi)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _hangChonSao(
                tieuDe: '1. Chất lượng tuyến Tour sinh thái',
                giaTri: _soSaoTour,
                onChon: (v) => setState(() => _soSaoTour = v),
              ),
              const SizedBox(height: 12),
              _hangChonSao(
                tieuDe: '2. Thái độ & kiến thức Hướng dẫn viên',
                giaTri: _soSaoHdv,
                onChon: (v) => setState(() => _soSaoHdv = v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noiDungController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Nhận xét chi tiết trải nghiệm của bạn',
                  hintText:
                      'Chia sẻ cảm nhận về Rừng Sác, Đảo Khỉ, Vũng Tàu, HDV...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập nội dung nhận xét trước khi gửi'
                    : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _dangGui ? null : _guiDanhGia,
                  icon: _dangGui
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _dangGui ? 'ĐANG GỬI ĐÁNH GIÁ...' : 'GỬI ĐÁNH GIÁ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
