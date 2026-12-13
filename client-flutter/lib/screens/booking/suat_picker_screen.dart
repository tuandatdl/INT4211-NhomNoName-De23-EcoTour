import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';
import 'booking_form_screen.dart';

class SuatPickerScreen extends StatefulWidget {
  final int tourId;
  final String tenTour;
  final int giaNguoiLon;
  final int giaTreEm;
  final int soNgay;

  const SuatPickerScreen({
    super.key,
    this.tourId = 1,
    this.tenTour = 'Tour 1: Khám phá Rừng Sác Cần Giờ - Đảo Khỉ 1 Ngày',
    this.giaNguoiLon = 650000,
    this.giaTreEm = 450000,
    this.soNgay = 1,
  });

  @override
  State<SuatPickerScreen> createState() => _SuatPickerScreenState();
}

class _SuatPickerScreenState extends State<SuatPickerScreen> {
  // Bắt buộc gán Future MỘT LẦN trong initState theo mục C.2.7
  late Future<List<SuatModel>> _tuongLaiSuat;
  List<SuatModel>? _dsSuatCache;
  bool _chiHienConCho = false;

  @override
  void initState() {
    super.initState();
    _tuongLaiSuat = _taiSuatTuMayChu();
  }

  Future<List<SuatModel>> _taiSuatTuMayChu() async {
    final ds = await ApiService.layDanhSachSuat(widget.tourId);
    _dsSuatCache = ds;
    return ds;
  }

  void _taiDanhSachSuat() {
    setState(() {
      _tuongLaiSuat = _taiSuatTuMayChu();
    });
  }

  Future<void> _lamMoiKeoXuong() async {
    try {
      final ds = await ApiService.layDanhSachSuat(widget.tourId);
      _dsSuatCache = ds;
      if (!mounted) return;
      setState(() {
        _tuongLaiSuat = Future.value(ds);
      });
    } catch (e) {
      if (!mounted) return;
      if (_dsSuatCache != null && _dsSuatCache!.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('$e'),
              backgroundColor: Colors.redAccent,
              action: SnackBarAction(
                label: 'Thử lại',
                textColor: Colors.white,
                onPressed: _lamMoiKeoXuong,
              ),
            ),
          );
      } else {
        setState(() {
          _tuongLaiSuat = Future<List<SuatModel>>.error(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn Suất Khởi Hành'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại danh sách suất',
            onPressed: _taiDanhSachSuat,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header tóm tắt thông tin tour
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              border: Border(bottom: BorderSide(color: Colors.teal.shade100)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tenTour,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Người lớn: ${dinhDangTienViet.format(widget.giaNguoiLon)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    Text(
                      'Trẻ em: ${dinhDangTienViet.format(widget.giaTreEm)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'CÁC SUẤT KHỞI HÀNH',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                      fontSize: 12.5,
                      color: Colors.black54,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Chỉ hiện còn chỗ', style: TextStyle(fontSize: 12)),
                  selected: _chiHienConCho,
                  selectedColor: Colors.teal.shade100,
                  visualDensity: VisualDensity.compact,
                  onSelected: (v) => setState(() => _chiHienConCho = v),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<SuatModel>>(
              future: _tuongLaiSuat,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.teal),
                        SizedBox(height: 12),
                        Text('Đang kiểm tra số chỗ từ máy chủ...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 56,
                            color: Colors.orange,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Không thể kết nối đến máy chủ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _taiDanhSachSuat,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Thử lại'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final tatCaSuat = snapshot.data ?? [];
                final dsSuat = _chiHienConCho
                    ? tatCaSuat.where((s) => s.conNhanKhach).toList()
                    : tatCaSuat;

                if (dsSuat.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Không có suất khởi hành phù hợp',
                          style: TextStyle(color: Colors.black54),
                        ),
                        if (_chiHienConCho) ...[
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () =>
                                setState(() => _chiHienConCho = false),
                            child: const Text('Xem tất cả suất'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _lamMoiKeoXuong,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    itemCount: dsSuat.length,
                    itemBuilder: (context, i) {
                      final s = dsSuat[i];
                      final hetCho = !s.conNhanKhach;
                      final sapHet = s.soChoConLai > 0 && s.soChoConLai <= 8;
                      final daDat = (s.soCho - s.soChoConLai).clamp(0, s.soCho);
                      final tyLeDay = s.soCho > 0 ? daDat / s.soCho : 1.0;

                      return Opacity(
                        opacity: hetCho ? 0.68 : 1.0,
                        child: Card(
                          elevation: hetCho ? 0.5 : 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: hetCho
                                  ? Colors.grey.shade300
                                  : (sapHet
                                        ? Colors.orange.shade300
                                        : Colors.teal.shade200),
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: hetCho ? null : () => _chonSuat(s),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today,
                                              size: 18,
                                              color: Colors.teal,
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                ngayHienThi(s.ngayDi),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: hetCho
                                                ? Colors.red.shade100
                                                : (sapHet
                                                      ? Colors.orange.shade100
                                                      : Colors.green.shade100),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            hetCho
                                                ? (s.trangThai == 'DA_HUY'
                                                      ? 'ĐÃ HỦY'
                                                      : 'HẾT CHỖ')
                                                : (sapHet
                                                      ? 'Chỉ còn ${s.soChoConLai} chỗ!'
                                                      : 'Còn ${s.soChoConLai}/${s.soCho} chỗ'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: hetCho
                                                  ? Colors.red.shade800
                                                  : (sapHet
                                                        ? Colors.orange.shade900
                                                        : Colors.green.shade900),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: tyLeDay,
                                      minHeight: 5,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        hetCho
                                            ? Colors.redAccent
                                            : (sapHet
                                                  ? Colors.orange
                                                  : Colors.teal),
                                      ),
                                    ),
                                  ),
                                  const Divider(height: 18),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 16,
                                        color: Colors.black54,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'Tập trung: ${s.gioTapTrung}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Icon(
                                        Icons.directions_bus,
                                        size: 16,
                                        color: Colors.black54,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          s.phuongTien,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Colors.redAccent,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          s.diemTapTrung,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (s.tenHdv != null &&
                                      s.tenHdv!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.person,
                                          size: 16,
                                          color: Colors.teal,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            s.sdtHdv != null &&
                                                    s.sdtHdv!.isNotEmpty
                                                ? 'HDV: ${s.tenHdv} (${s.sdtHdv})'
                                                : 'HDV: ${s.tenHdv}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      onPressed: hetCho
                                          ? null
                                          : () => _chonSuat(s),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.teal,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(
                                        Icons.event_available,
                                        size: 18,
                                      ),
                                      label: Text(
                                        hetCho ? 'Đã đóng nhận' : 'Chọn suất này',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chonSuat(SuatModel s) async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => BookingFormScreen(
          suat: s,
          tenTour: widget.tenTour,
          giaNguoiLon: widget.giaNguoiLon,
          giaTreEm: widget.giaTreEm,
          soNgay: widget.soNgay,
        ),
      ),
    );

    if (!mounted) return;
    if (res == true) {
      _taiDanhSachSuat();
    }
  }
}
