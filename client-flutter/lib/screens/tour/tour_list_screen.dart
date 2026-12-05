import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../model/tour_model.dart';
import '../../services/api_service.dart';
import '../auth/login_screen.dart';
import '../booking/suat_picker_screen.dart';
import 'tour_detail_screen.dart';

class TourListScreen extends StatefulWidget {
  const TourListScreen({super.key});

  @override
  State<TourListScreen> createState() => _TourListScreenState();
}

class _TourListScreenState extends State<TourListScreen> {
  // Bắt buộc gán Future MỘT LẦN trong initState theo mục C.2.7
  late Future<List<TourModel>> _tuongLaiTour;
  final TextEditingController _timKiemController = TextEditingController();
  final NumberFormat _dinhDangTien = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'đ',
  );

  // Các tiêu chí lọc & sắp xếp đa chiều
  String _khuVucChon =
      'TAT_CA'; // 'TAT_CA', 'Cần Giờ', 'Vũng Tàu', 'Liên tuyến'
  int? _soNgayChon; // null (Tất cả), 1 (1 Ngày), 2 (2N1Đ)
  String _mucGiaChon =
      'TAT_CA'; // 'TAT_CA', 'DUOI_600', 'TU_600_1000', 'TREN_1000'
  String _sapXepChon =
      'MAC_DINH'; // 'MAC_DINH', 'GIA_TANG', 'GIA_GIAM', 'SAO_CAO'

  @override
  void initState() {
    super.initState();
    _tuongLaiTour = _goiApiLocTour();
  }

  Future<List<TourModel>> _goiApiLocTour() {
    int? giaMin;
    int? giaMax;
    if (_mucGiaChon == 'DUOI_600') {
      giaMax = 600000;
    } else if (_mucGiaChon == 'TU_600_1000') {
      giaMin = 600000;
      giaMax = 1000000;
    } else if (_mucGiaChon == 'TREN_1000') {
      giaMin = 1000001;
    }

    return ApiService.layDanhSachTour(
      khuVuc: _khuVucChon == 'TAT_CA' ? null : _khuVucChon,
      soNgay: _soNgayChon,
      giaMin: giaMin,
      giaMax: giaMax,
      tuKhoa: _timKiemController.text.trim(),
      sapXep: _sapXepChon,
    );
  }

  void _taiLai() {
    setState(() {
      _tuongLaiTour = _goiApiLocTour();
    });
  }

  void _xoaTatCaBoLoc() {
    _timKiemController.clear();
    _khuVucChon = 'TAT_CA';
    _soNgayChon = null;
    _mucGiaChon = 'TAT_CA';
    _sapXepChon = 'MAC_DINH';
    _taiLai();
  }

  bool get _dangCoBoLoc =>
      _khuVucChon != 'TAT_CA' ||
      _soNgayChon != null ||
      _mucGiaChon != 'TAT_CA' ||
      _sapXepChon != 'MAC_DINH' ||
      _timKiemController.text.trim().isNotEmpty;

  Future<void> _dangXuat() async {
    await ApiService.dangXuat();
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

  Widget _chipKhuVuc(String giaTri, String nhan, IconData icon) {
    final dangChon = _khuVucChon == giaTri;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(
          icon,
          size: 16,
          color: dangChon ? Colors.teal.shade900 : Colors.teal,
        ),
        label: Text(nhan),
        selected: dangChon,
        selectedColor: Colors.teal.shade100,
        labelStyle: TextStyle(
          fontWeight: dangChon ? FontWeight.bold : FontWeight.normal,
          color: dangChon ? Colors.teal.shade900 : Colors.black87,
        ),
        onSelected: (_) {
          _khuVucChon = giaTri;
          _taiLai();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Bắt buộc hiển thị đúng chuỗi nhận diện nhóm theo mục 2 Phần 1
        title: const Text('EcoTour Cần Giờ Vũng Tàu - NhomNoName'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới danh sách tour',
            onPressed: _taiLai,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: _dangXuat,
          ),
        ],
      ),
      body: Column(
        children: [
          // Khối tìm kiếm và bộ lọc đa tiêu chí
          Container(
            color: Colors.teal.shade50,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Ô tìm kiếm từ khóa
                TextField(
                  controller: _timKiemController,
                  decoration: InputDecoration(
                    hintText: 'Tìm tên tour, Đảo Khỉ, Rừng Sác, Hồ Mây, SUP...',
                    prefixIcon: const Icon(Icons.search, color: Colors.teal),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_timKiemController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            tooltip: 'Xóa từ khóa',
                            onPressed: () {
                              _timKiemController.clear();
                              _taiLai();
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.tune, color: Colors.teal),
                          tooltip: 'Tìm kiếm',
                          onPressed: _taiLai,
                        ),
                      ],
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.teal.shade200),
                    ),
                  ),
                  onChanged: (_) => _taiLai(),
                  onSubmitted: (_) => _taiLai(),
                ),
                const SizedBox(height: 8),

                // 2. Hàng Chip lọc Khu vực
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chipKhuVuc('TAT_CA', 'Tất cả khu vực', Icons.public),
                      _chipKhuVuc('Cần Giờ', 'Cần Giờ', Icons.forest),
                      _chipKhuVuc('Vũng Tàu', 'Vũng Tàu', Icons.beach_access),
                      _chipKhuVuc(
                        'Liên tuyến',
                        'Liên tuyến Phà biển',
                        Icons.directions_boat,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // 3. Hàng lọc Thời lượng + Khoảng giá + Sắp xếp
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Lọc số ngày
                      _buildDropdownChip<int?>(
                        icon: Icons.schedule,
                        value: _soNgayChon,
                        items: const [
                          DropdownMenuItem(
                            value: null,
                            child: Text('Mọi thời lượng'),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text('Tour 1 Ngày'),
                          ),
                          DropdownMenuItem(value: 2, child: Text('Tour 2N1Đ')),
                        ],
                        onChanged: (v) {
                          _soNgayChon = v;
                          _taiLai();
                        },
                      ),
                      const SizedBox(width: 8),

                      // Lọc mức giá
                      _buildDropdownChip<String>(
                        icon: Icons.payments_outlined,
                        value: _mucGiaChon,
                        items: const [
                          DropdownMenuItem(
                            value: 'TAT_CA',
                            child: Text('Mọi mức giá'),
                          ),
                          DropdownMenuItem(
                            value: 'DUOI_600',
                            child: Text('Dưới 600.000đ'),
                          ),
                          DropdownMenuItem(
                            value: 'TU_600_1000',
                            child: Text('600k - 1.000.000đ'),
                          ),
                          DropdownMenuItem(
                            value: 'TREN_1000',
                            child: Text('Trên 1.000.000đ'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _mucGiaChon = v;
                            _taiLai();
                          }
                        },
                      ),
                      const SizedBox(width: 8),

                      // Sắp xếp
                      _buildDropdownChip<String>(
                        icon: Icons.sort,
                        value: _sapXepChon,
                        items: const [
                          DropdownMenuItem(
                            value: 'MAC_DINH',
                            child: Text('Sắp xếp: Mặc định'),
                          ),
                          DropdownMenuItem(
                            value: 'GIA_TANG',
                            child: Text('Giá: Thấp → Cao'),
                          ),
                          DropdownMenuItem(
                            value: 'GIA_GIAM',
                            child: Text('Giá: Cao → Thấp'),
                          ),
                          DropdownMenuItem(
                            value: 'SAO_CAO',
                            child: Text('Đánh giá cao nhất'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _sapXepChon = v;
                            _taiLai();
                          }
                        },
                      ),

                      if (_dangCoBoLoc) ...[
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: _xoaTatCaBoLoc,
                          icon: const Icon(Icons.filter_alt_off, size: 16),
                          label: const Text('Xóa lọc'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Danh sách Tour (ListView.builder thứ 1 theo mục C.2.3)
          Expanded(
            child: FutureBuilder<List<TourModel>>(
              future: _tuongLaiTour,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Đang tải danh sách tour sinh thái...'),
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
                            size: 52,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Không tải được dữ liệu tour từ máy chủ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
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
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _taiLai,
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

                final ds = snapshot.data ?? [];
                if (ds.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 56,
                          color: Colors.teal.shade200,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Không tìm thấy tour phù hợp với bộ lọc hiện tại',
                          style: TextStyle(fontSize: 15, color: Colors.black54),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _xoaTatCaBoLoc,
                          icon: const Icon(Icons.filter_alt_off),
                          label: const Text('Hiển thị tất cả 15 tour'),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Thanh thống kê số lượng tour tìm thấy
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      color: Colors.grey.shade100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tìm thấy ${ds.length} tuyến tour sinh thái đang mở bán',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.teal.shade900,
                            ),
                          ),
                          if (_dangCoBoLoc)
                            const Text(
                              'Đang bật bộ lọc',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: ds.length,
                        itemBuilder: (context, i) {
                          final t = ds[i];
                          return _theTour(t);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownChip<T>({
    required IconData icon,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.teal),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isDense: true,
              style: const TextStyle(fontSize: 12.5, color: Colors.black87),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _theTour(TourModel t) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TourDetailScreen(tour: t)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh tour kèm badge khu vực, thời lượng và đánh giá sao
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 155,
                  // Bắt buộc có cả loadingBuilder và errorBuilder theo mục C.2.8
                  child: Image.network(
                    t.anhUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (ctx, child, progress) => progress == null
                        ? child
                        : Container(
                            color: Colors.teal.shade50,
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                    errorBuilder: (ctx, err, stack) => Image.network(
                      anhSinhThaiDuPhong,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx2, err2, stack2) => Container(
                        color: Colors.teal.shade100,
                        child: const Center(
                          child: Icon(
                            Icons.landscape,
                            size: 48,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade800.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          t.khuVuc,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          t.nhanThoiLuong,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 3),
                        Text(
                          t.danhGiaSao.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.ten,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    t.moTa,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Người lớn: ${_dinhDangTien.format(t.giaNguoiLon)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.redAccent,
                              ),
                            ),
                            Text(
                              'Trẻ em: ${_dinhDangTien.format(t.giaTreEm)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TourDetailScreen(tour: t),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              visualDensity: VisualDensity.compact,
                              foregroundColor: Colors.teal,
                            ),
                            child: const Text('Lịch trình'),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SuatPickerScreen(
                                    tourId: t.id,
                                    tenTour: t.ten,
                                    giaNguoiLon: t.giaNguoiLon,
                                    giaTreEm: t.giaTreEm,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.event_available, size: 15),
                            label: const Text('Đặt tour'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
