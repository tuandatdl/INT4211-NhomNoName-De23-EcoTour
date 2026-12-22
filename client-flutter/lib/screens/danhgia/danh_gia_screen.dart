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

  static const List<String> _goiYNhanXet = [
    'HDV nhiệt tình & am hiểu',
    'Cảnh quan sinh thái tuyệt đẹp',
    'Lịch trình hợp lý, đúng giờ',
    'Tàu/Xe đưa đón êm ái',
  ];

  String _nhanMoTaSao(int sao) {
    switch (sao) {
      case 1:
        return 'Rất không hài lòng';
      case 2:
        return 'Chưa tốt';
      case 3:
        return 'Bình thường';
      case 4:
        return 'Hài lòng';
      default:
        return 'Tuyệt vời';
    }
  }

  void _themGoiY(String cumTu) {
    final hienTai = _noiDungController.text.trim();
    if (hienTai.contains(cumTu)) return;
    setState(() {
      _noiDungController.text =
          hienTai.isEmpty ? cumTu : '$hienTai, $cumTu';
    });
  }

  Future<void> _guiDanhGia() async {
    if (!widget.don.coTheDanhGia) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chỉ có thể đánh giá sau khi chuyến đi đã hoàn tất.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tieuDe,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$giaTri★ • ${_nhanMoTaSao(giaTri)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final sao = i + 1;
                return IconButton(
                  onPressed: _dangGui ? null : () => onChon(sao),
                  icon: Icon(
                    sao <= giaTri ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 36,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final don = widget.don;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đánh Giá Chuyến Đi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      don.tenTour,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                        color: Colors.teal.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mã vé: ${don.maVe} • Ngày đi: ${ngayHienThi(don.ngayDi)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (!don.coTheDanhGia) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_clock_outlined,
                        color: Colors.orange.shade800,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Chuyến đi chưa hoàn tất nên hiện chưa thể gửi đánh giá.',
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              _hangChonSao(
                tieuDe: '1. Chất lượng tuyến Tour sinh thái',
                giaTri: _soSaoTour,
                onChon: (v) => setState(() => _soSaoTour = v),
              ),
              const SizedBox(height: 10),
              _hangChonSao(
                tieuDe: '2. Thái độ & kiến thức Hướng dẫn viên',
                giaTri: _soSaoHdv,
                onChon: (v) => setState(() => _soSaoHdv = v),
              ),
              const SizedBox(height: 14),
              const Text(
                'Chọn nhanh gợi ý cảm nhận:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _goiYNhanXet
                    .map(
                      (g) => ActionChip(
                        label: Text(g, style: const TextStyle(fontSize: 12)),
                        onPressed: _dangGui ? null : () => _themGoiY(g),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noiDungController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Nhận xét chi tiết trải nghiệm của bạn',
                  hintText:
                      'Chia sẻ cảm nhận về Rừng Sác, Đảo Khỉ, Vũng Tàu, HDV...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập nội dung nhận xét trước khi gửi'
                    : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (_dangGui || !don.coTheDanhGia) ? null : _guiDanhGia,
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
      ),
    );
  }
}
