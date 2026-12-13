import 'package:flutter/material.dart';

import '../../model/tour_model.dart';
import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';
import '../booking/suat_picker_screen.dart';

class _TourDetailBundle {
  final TourModel tour;
  final List<LichTrinhModel> dsLichTrinh;
  final List<SuatModel> dsSuat;
  final DanhGiaTourTongHopModel? danhGia;
  final String? loiLichTrinh;

  const _TourDetailBundle({
    required this.tour,
    required this.dsLichTrinh,
    required this.dsSuat,
    this.danhGia,
    this.loiLichTrinh,
  });
}

class TourDetailScreen extends StatefulWidget {
  final TourModel tour;

  const TourDetailScreen({super.key, required this.tour});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  // Bắt buộc gán Future MỘT LẦN trong initState theo mục C.2.7
  late Future<_TourDetailBundle> _tuongLaiChiTiet;
  bool _xemTatCaDanhGia = false;

  @override
  void initState() {
    super.initState();
    _tuongLaiChiTiet = _taiTatCaDuLieu();
  }

  Future<_TourDetailBundle> _taiTatCaDuLieu() async {
    String? loiLt;

    final fTour = ApiService.layChiTietTour(widget.tour.id)
        .catchError((_) => widget.tour);
    final fLichTrinh = ApiService.layLichTrinhTour(widget.tour.id).catchError(
      (Object err) {
        loiLt = err.toString();
        return <LichTrinhModel>[];
      },
    );
    final fSuat = ApiService.layDanhSachSuat(widget.tour.id)
        .catchError((_) => <SuatModel>[]);
    final fDanhGia = ApiService.layDanhGiaTour(widget.tour.id)
        .catchError((_) => null);

    final tour = await fTour;
    final dsLichTrinh = await fLichTrinh;
    final dsSuat = await fSuat;
    final danhGia = await fDanhGia;

    return _TourDetailBundle(
      tour: tour,
      dsLichTrinh: dsLichTrinh,
      dsSuat: dsSuat,
      danhGia: danhGia,
      loiLichTrinh: loiLt,
    );
  }

  void _taiLai() {
    setState(() {
      _tuongLaiChiTiet = _taiTatCaDuLieu();
    });
  }

  Future<void> _lamMoiKeoXuong() async {
    final future = _taiTatCaDuLieu();
    setState(() {
      _tuongLaiChiTiet = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  void _moChonSuat(TourModel t) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SuatPickerScreen(
          tourId: t.id,
          tenTour: t.ten,
          giaNguoiLon: t.giaNguoiLon,
          giaTreEm: t.giaTreEm,
          soNgay: t.soNgay,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_TourDetailBundle>(
      future: _tuongLaiChiTiet,
      builder: (context, snapshot) {
        final bundle = snapshot.data;
        final t = bundle?.tour ?? widget.tour;
        final dsLichTrinh = bundle?.dsLichTrinh ?? const <LichTrinhModel>[];
        final dsSuat = bundle?.dsSuat ?? const <SuatModel>[];
        final danhGia = bundle?.danhGia;
        final dangTai = snapshot.connectionState == ConnectionState.waiting;

        final thongTinThem = ThongTinChuyenDiModel.tongHop(
          tour: t,
          dsLichTrinh: dsLichTrinh,
          dsSuat: dsSuat,
        );

        return Scaffold(
          body: RefreshIndicator(
            onRefresh: _lamMoiKeoXuong,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 245,
                  pinned: true,
                  title: const Text(
                    'Chi Tiết Tour',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Làm mới chi tiết tour',
                      onPressed: _taiLai,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        EcoNetworkImage(imageUrl: t.anhUrl),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.48),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 14,
                          left: 16,
                          right: 16,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade800
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.place,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          t.khuVuc,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        size: 15,
                                        color: Colors.amber,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          t.soLuotDanhGia > 0
                                              ? '${t.danhGiaSao.toStringAsFixed(1)} (${t.soLuotDanhGia} đánh giá)'
                                              : '${t.danhGiaSao.toStringAsFixed(1)} • Mới',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Mã tuyến + thời lượng + xác nhận tức thì
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.teal.shade200),
                              ),
                              child: Text(
                                'Mã Tour #${t.id} • ${t.nhanThoiLuong}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.teal.shade800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.green.shade200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.qr_code_2,
                                    size: 14,
                                    color: Colors.green.shade800,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Vé QR điện tử tức thì',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t.ten,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.moTa,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.48,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bảng giá vé niêm yết
                        _xayDungBangGia(t),
                        const SizedBox(height: 20),

                        // 1. THÔNG TIN THÊM VỀ CHUYẾN ĐI
                        const EcoSectionHeader(
                          icon: Icons.info_outline,
                          title: 'Thông Tin Thêm Về Chuyến Đi',
                        ),
                        const SizedBox(height: 10),
                        _xayDungThongTinThem(thongTinThem),
                        const SizedBox(height: 22),

                        // 2. LỊCH TRÌNH CHI TIẾT THEO GIỜ
                        EcoSectionHeader(
                          icon: Icons.schedule,
                          title: 'Lịch Trình Chi Tiết Theo Giờ',
                          trailing: dsLichTrinh.isNotEmpty
                              ? Text(
                                  '${dsLichTrinh.length} chặng',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.teal.shade700,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _xayDungKhoiLichTrinh(
                          dangTai: dangTai,
                          loi: bundle?.loiLichTrinh,
                          dsLichTrinh: dsLichTrinh,
                        ),
                        const SizedBox(height: 20),

                        // 3. ĐÁNH GIÁ & REVIEW TỪ KHÁCH ĐÃ ĐI
                        EcoSectionHeader(
                          icon: Icons.reviews_outlined,
                          title: 'Đánh Giá & Review Khách Đã Đi',
                        ),
                        const SizedBox(height: 10),
                        _xayDungKhoiDanhGia(
                          dangTai: dangTai,
                          tour: t,
                          danhGia: danhGia,
                        ),
                        const SizedBox(height: 18),

                        // 4. Chính sách hoàn hủy
                        const ChinhSachHoanHuyBox(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Giá chỉ từ',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        Text(
                          dinhDangTienViet.format(t.giaNguoiLon),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ElevatedButton.icon(
                      onPressed: () => _moChonSuat(t),
                      icon: const Icon(Icons.event_available, size: 18),
                      label: const Text(
                        'CHỌN SUẤT & ĐẶT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _xayDungBangGia(TourModel t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.sell_outlined,
                size: 18,
                color: Colors.teal.shade800,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Bảng giá vé sinh thái niêm yết',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('• Người lớn (từ 12 tuổi):')),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${dinhDangTienViet.format(t.giaNguoiLon)} / khách',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('• Trẻ em (dưới 12 tuổi):')),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${dinhDangTienViet.format(t.giaTreEm)} / bé',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade800,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _xayDungThongTinThem(ThongTinChuyenDiModel info) {
    final mucThongTin = [
      (
        icon: Icons.attractions_outlined,
        mau: Colors.teal,
        tieuDe: 'Điểm tham quan nổi bật',
        noiDung: info.diemThamQuan,
      ),
      (
        icon: Icons.restaurant_outlined,
        mau: Colors.deepOrange,
        tieuDe: 'Ẩm thực đặc trưng',
        noiDung: info.amThuc,
      ),
      (
        icon: Icons.directions_boat_outlined,
        mau: Colors.blue.shade700,
        tieuDe: 'Phương tiện di chuyển',
        noiDung: info.phuongTien,
      ),
      (
        icon: Icons.wb_sunny_outlined,
        mau: Colors.amber.shade800,
        tieuDe: 'Thời gian lý tưởng',
        noiDung: info.thoiGianLyTuong,
      ),
      (
        icon: Icons.pin_drop_outlined,
        mau: Colors.redAccent,
        tieuDe: 'Điểm đón & Tập trung',
        noiDung: info.diemTapTrung,
      ),
      (
        icon: Icons.backpack_outlined,
        mau: Colors.green.shade700,
        tieuDe: 'Bao gồm & Lưu ý chuẩn bị',
        noiDung: info.baoGomVaLuuY,
      ),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: mucThongTin.asMap().entries.map((entry) {
            final idx = entry.key;
            final m = entry.value;
            return Column(
              children: [
                if (idx > 0) const Divider(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: m.mau.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(m.icon, size: 18, color: m.mau),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.tieuDe,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.noiDung,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _xayDungKhoiLichTrinh({
    required bool dangTai,
    required String? loi,
    required List<LichTrinhModel> dsLichTrinh,
  }) {
    if (dangTai && dsLichTrinh.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (loi != null && dsLichTrinh.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 32),
            const SizedBox(height: 8),
            Text(
              'Không tải được lịch trình: $loi',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _taiLai,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (dsLichTrinh.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Lịch trình chi tiết đang được cập nhật.'),
      );
    }

    final Map<int, List<LichTrinhModel>> theoNgay = {};
    for (final lt in dsLichTrinh) {
      theoNgay.putIfAbsent(lt.ngayThu, () => []).add(lt);
    }
    final cacNgay = theoNgay.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: cacNgay.map((ngay) {
        final danhSachMoc = theoNgay[ngay]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 10, top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.teal.shade700,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Ngày $ngay (${danhSachMoc.length} mốc hoạt động)',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              ),
            ),
            ...danhSachMoc.asMap().entries.map((entry) {
              final isLast = entry.key == danhSachMoc.length - 1;
              return _mocTimeline(entry.value, isLast: isLast);
            }),
            const SizedBox(height: 6),
          ],
        );
      }).toList(),
    );
  }

  Widget _mocTimeline(LichTrinhModel lt, {required bool isLast}) {
    final coAnh = lt.anhDiemDen != null && lt.anhDiemDen!.trim().isNotEmpty;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.teal.shade100, width: 2.5),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: Colors.teal.shade200),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          lt.gio,
                          style: TextStyle(
                            color: Colors.teal.shade900,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (lt.khuVucDiemDen != null &&
                          lt.khuVucDiemDen!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            lt.khuVucDiemDen!,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.teal.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (lt.tenDiemDen != null && lt.tenDiemDen!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            lt.tenDiemDen!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          lt.hoatDong,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.42,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (coAnh) ...[
                        const SizedBox(width: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: EcoNetworkImage(
                            imageUrl: lt.anhDiemDen!,
                            width: 66,
                            height: 56,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _xayDungKhoiDanhGia({
    required bool dangTai,
    required TourModel tour,
    required DanhGiaTourTongHopModel? danhGia,
  }) {
    if (dangTai) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (danhGia == null) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.star, size: 32, color: Colors.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Điểm đánh giá: ${tour.danhGiaSao.toStringAsFixed(1)} / 5.0'
                      '${tour.soLuotDanhGia > 0 ? " (${tour.soLuotDanhGia} lượt)" : ""}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Danh sách nhận xét chi tiết sẽ hiển thị ngay khi máy chủ cập nhật API đánh giá.',
                      style: TextStyle(fontSize: 12.5, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final ds = danhGia.dsDanhGia;
    final tongLuot = danhGia.tongLuot;
    final hienThiDs = _xemTatCaDanhGia || ds.length <= 4
        ? ds
        : ds.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bảng tổng quan điểm sao Tour, sao HDV và thanh phân bố 5★ -> 1★
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      danhGia.diemTrungBinhTour.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < danhGia.diemTrungBinhTour.round()
                              ? Icons.star
                              : Icons.star_border,
                          size: 15,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$tongLuot đánh giá',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    if (tongLuot > 0) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'HDV: ${danhGia.diemTrungBinhHdv.toStringAsFixed(1)}★',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [5, 4, 3, 2, 1].map((sao) {
                      final count = danhGia.phanBoSao[sao] ?? 0;
                      final ratio = tongLuot > 0 ? count / tongLuot : 0.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              '$sao★',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.amber,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 22,
                              child: Text(
                                '$count',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        if (ds.isEmpty)
          Card(
            margin: EdgeInsets.zero,
            color: Colors.grey.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Chưa có nhận xét từ khách hàng cho tuyến tour này. Hãy đặt vé và trải nghiệm để trở thành người đánh giá đầu tiên!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ),
          )
        else ...[
          ...hienThiDs.map(_theDanhGiaKhach),
          if (ds.length > 4)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _xemTatCaDanhGia = !_xemTatCaDanhGia),
                icon: Icon(
                  _xemTatCaDanhGia
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                ),
                label: Text(
                  _xemTatCaDanhGia
                      ? 'Thu gọn bớt đánh giá'
                      : 'Xem tất cả ${ds.length} đánh giá',
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _theDanhGiaKhach(DanhGiaKhachModel dg) {
    final chuCaiDau = dg.tenKhach.isNotEmpty
        ? dg.tenKhach.characters.first.toUpperCase()
        : 'K';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.teal.shade100,
                  child: Text(
                    chuCaiDau,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dg.tenKhach,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      if (dg.ngayDi != null || dg.taoLuc != null)
                        Text(
                          [
                            if (dg.ngayDi != null)
                              'Đi ngày ${ngayHienThi(dg.ngayDi!)}',
                            if (dg.tenHdv != null && dg.tenHdv!.isNotEmpty)
                              'HDV: ${dg.tenHdv}',
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 13, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '${dg.soSaoTour}.0',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ...List.generate(
                  5,
                  (i) => Icon(
                    i < dg.soSaoTour ? Icons.star : Icons.star_border,
                    size: 14,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Chấm HDV: ${dg.soSaoHdv}★',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.teal.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (dg.noiDung.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                dg.noiDung,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
