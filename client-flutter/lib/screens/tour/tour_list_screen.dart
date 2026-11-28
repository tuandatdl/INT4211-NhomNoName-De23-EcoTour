import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/tour_model.dart';
import '../../service/api_service.dart';
import '../auth/login_screen.dart';

class TourListScreen extends StatefulWidget {
  const TourListScreen({super.key});

  @override
  State<TourListScreen> createState() => _TourListScreenState();
}

class _TourListScreenState extends State<TourListScreen> {
  late Future<List<TourModel>> _tuongLaiTour;
  final TextEditingController _timKiemController = TextEditingController();
  String? _khuVucChon;

  @override
  void initState() {
    super.initState();
    // Bắt buộc gán Future MỘT LẦN trong initState
    _tuongLaiTour = ApiService.layDanhSachTour();
  }

  void _taiLai({String? diemDen}) {
    setState(() {
      _tuongLaiTour = ApiService.layDanhSachTour(diemDen: diemDen);
    });
  }

  Future<void> _dangXuat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('vai_tro');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _timKiemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Bắt buộc hiển thị đúng chuỗi này theo mục 2 Phần 1
        title: const Text('EcoTour Cần Giờ Vũng Tàu - NhomNoName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: _dangXuat,
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm & Lọc theo khu vực
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _timKiemController,
              decoration: InputDecoration(
                hintText: 'Tìm tên tour hoặc điểm đến...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _taiLai(diemDen: _timKiemController.text),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onSubmitted: (val) => _taiLai(diemDen: val),
            ),
          ),
          // Chip lọc nhanh Cần Giờ / Vũng Tàu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Tất cả'),
                  selected: _khuVucChon == null,
                  onSelected: (_) {
                    _khuVucChon = null;
                    _timKiemController.clear();
                    _taiLai();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Cần Giờ'),
                  selected: _khuVucChon == 'Cần Giờ',
                  onSelected: (_) {
                    _khuVucChon = 'Cần Giờ';
                    _taiLai(diemDen: 'Cần Giờ');
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Vũng Tàu'),
                  selected: _khuVucChon == 'Vũng Tàu',
                  onSelected: (_) {
                    _khuVucChon = 'Vũng Tàu';
                    _taiLai(diemDen: 'Vũng Tàu');
                  },
                ),
              ],
            ),
          ),
          // Danh sách Tour (ListView.builder 1)
          Expanded(
            child: FutureBuilder<List<TourModel>>(
              future: _tuongLaiTour,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Không tải được dữ liệu tour từ máy chủ'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => _taiLai(diemDen: _khuVucChon),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }
                final ds = snapshot.data ?? [];
                if (ds.isEmpty) {
                  return const Center(child: Text('Chưa có tour nào đang mở'));
                }
                return ListView.builder(
                  itemCount: ds.length,
                  itemBuilder: (context, i) {
                    final t = ds[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          // Bắt buộc có cả loadingBuilder và errorBuilder
                          child: Image.network(
                            t.anhUrl,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            loadingBuilder: (ctx, child, progress) => progress == null
                                ? child
                                : const SizedBox(
                              width: 64,
                              height: 64,
                              child: Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                            errorBuilder: (ctx, err, stack) => const SizedBox(
                              width: 64,
                              height: 64,
                              child: Icon(Icons.landscape, size: 36),
                            ),
                          ),
                        ),
                        title: Text(
                          t.ten,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${t.soNgay} ngày | NL: ${t.giaNguoiLon}đ - TE: ${t.giaTreEm}đ',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}