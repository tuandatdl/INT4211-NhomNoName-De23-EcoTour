import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';
import '../booking/dang_nhap_tam_dialog.dart';
import '../danhgia/danh_gia_screen.dart';
import '../notification/thong_bao_screen.dart';
import 'ticket_qr_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  // Bắt buộc gán Future MỘT LẦN trong initState theo mục C.2.7
  late Future<List<DatChoItemModel>> _tuongLaiDon;
  List<DatChoItemModel>? _dsDonCache;

  // Bộ lọc trạng thái đơn đặt chỗ: 'TAT_CA', 'HIEU_LUC', 'DA_CHECKIN', 'HOAN_TAT', 'DA_HUY'
  String _boLocTrangThai = 'TAT_CA';
  bool _daDangNhap = false;
  bool _laTaiKhoanQuanTri = false;
  int _soThongBaoChuaDoc = 0;
  final Set<int> _daDanhGiaIds = {};
  final Set<int> _dangHuyIds = {};

  @override
  void initState() {
    super.initState();
    _tuongLaiDon = _taiDonTuMayChu();
    _kiemTraTrangThaiNguoiDung();
  }

  Future<List<DatChoItemModel>> _taiDonTuMayChu() async {
    final ds = await ApiService.layDonDatChoCuaToi();
    _dsDonCache = ds;
    return ds;
  }

  void _taiDanhSachDon() {
    _kiemTraTrangThaiNguoiDung();
    setState(() {
      _tuongLaiDon = _taiDonTuMayChu();
    });
  }

  Future<void> _lamMoiKeoXuong() async {
    _kiemTraTrangThaiNguoiDung();
    try {
      final ds = await ApiService.layDonDatChoCuaToi();
      _dsDonCache = ds;
      if (!mounted) return;
      setState(() {
        _tuongLaiDon = Future.value(ds);
      });
    } catch (e) {
      if (!mounted) return;
      // Giữ nguyên danh sách cũ khi mất mạng lúc kéo làm mới (không xóa trắng)
      if (_dsDonCache != null && _dsDonCache!.isNotEmpty && e is! PhienHetHanException) {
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
          _tuongLaiDon = Future<List<DatChoItemModel>>.error(e);
        });
      }
    }
  }

  Future<void> _kiemTraTrangThaiNguoiDung() async {
    final loggedIn = await ApiService.daDangNhap();
    final vaiTro = await ApiService.layVaiTroNguoiDung();
    final chuaDoc = loggedIn ? await ApiService.laySoThongBaoChuaDoc() : 0;
    if (!mounted) return;
    setState(() {
      _daDangNhap = loggedIn;
      _laTaiKhoanQuanTri = loggedIn && vaiTro != 'KHACH';
      _soThongBaoChuaDoc = chuaDoc;
    });
  }

  Future<void> _moManHinhThongBao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ThongBaoScreen()),
    );
    if (mounted) _taiDanhSachDon();
  }

  Future<void> _xacNhanHuyDon(DatChoItemModel don) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.redAccent,
              size: 28,
            ),
            SizedBox(width: 8),
            Expanded(child: Text('Xác nhận hủy tour?')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bạn có chắc muốn hủy đơn đặt chỗ mã: ${don.maVe}?'),
              const SizedBox(height: 12),
              const ChinhSachHoanHuyBox(gonNhe: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Giữ lại vé'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );

    if (!mounted || xacNhan != true) return;
    if (_dangHuyIds.contains(don.id)) return;

    setState(() => _dangHuyIds.add(don.id));
    try {
      final ketQua = await ApiService.huyDatCho(don.id);
      if (!mounted) return;

      final tienHoan = soNguyen(ketQua['tien_hoan']);
      final phanTram = soNguyen(ketQua['phan_tram_hoan'], 100);
      _taiDanhSachDon();
      ApiService.laySoThongBaoChuaDoc();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã hủy đơn ${don.maVe}. Mức hoàn $phanTram%: ${dinhDangTienViet.format(tienHoan)}',
          ),
          backgroundColor: Colors.teal,
          duration: const Duration(seconds: 5),
        ),
      );
    } on PhienHetHanException {
      if (!mounted) return;
      final ok = await hienHopThoaiDangNhapTam(context);
      if (!mounted) return;
      if (ok) _taiDanhSachDon();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể hủy đơn: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _dangHuyIds.remove(don.id));
      }
    }
  }

  Future<void> _moManHinhDanhGia(DatChoItemModel don) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DanhGiaScreen(don: don)),
    );
    if (!mounted) return;
    if (result == true) {
      setState(() => _daDanhGiaIds.add(don.id));
    }
  }

  Color _mauTrangThai(String trangThai) {
    switch (trangThai) {
      case 'DA_DAT':
      case 'DA_XAC_NHAN':
      case 'HIEU_LUC':
        return Colors.green;
      case 'KHOI_HANH':
        return Colors.orange.shade800;
      case 'DA_HUY':
        return Colors.red;
      case 'DA_CHECKIN':
        return Colors.blue;
      case 'HOAN_TAT':
      case 'DA_HOAN_TAT':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _nhanTrangThai(String trangThai) {
    switch (trangThai) {
      case 'DA_DAT':
      case 'DA_XAC_NHAN':
      case 'HIEU_LUC':
        return 'ĐÃ ĐẶT';
      case 'KHOI_HANH':
        return 'ĐANG KHỞI HÀNH';
      case 'DA_HUY':
        return 'ĐÃ HỦY';
      case 'DA_CHECKIN':
        return 'ĐÃ LÊN XE';
      case 'HOAN_TAT':
      case 'DA_HOAN_TAT':
        return 'HOÀN TẤT';
      default:
        return trangThai;
    }
  }

  Widget _nutLocTrangThai(String ma, String nhan, [int? soLuong]) {
    final dangChon = _boLocTrangThai == ma;
    final labelText = soLuong != null ? '$nhan ($soLuong)' : nhan;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(labelText),
        selected: dangChon,
        selectedColor: Colors.teal.shade100,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: dangChon ? FontWeight.bold : FontWeight.w500,
          color: dangChon ? Colors.teal.shade900 : Colors.black87,
        ),
        onSelected: (_) {
          setState(() => _boLocTrangThai = ma);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vé & Đơn Của Tôi'),
        actions: [
          IconButton(
            tooltip: 'Thông báo chuyến đi',
            onPressed: _moManHinhThongBao,
            icon: Badge(
              isLabelVisible: _soThongBaoChuaDoc > 0,
              label: Text(
                _soThongBaoChuaDoc > 99 ? '99+' : '$_soThongBaoChuaDoc',
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          if (!_daDangNhap)
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Đăng nhập để xem vé',
              onPressed: () async {
                final ok = await hienHopThoaiDangNhapTam(context);
                if (!mounted) return;
                if (ok) _taiDanhSachDon();
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại danh sách đơn',
            onPressed: _taiDanhSachDon,
          ),
        ],
      ),
      body: FutureBuilder<List<DatChoItemModel>>(
        future: _tuongLaiDon,
        builder: (context, snapshot) {
          final tatCaDon = snapshot.data ?? [];
          final soHieuLuc = tatCaDon
              .where((d) => d.nhomTrangThai == 'HIEU_LUC')
              .length;
          final soCheckIn = tatCaDon
              .where((d) => d.nhomTrangThai == 'DA_CHECKIN')
              .length;
          final soHoanTat = tatCaDon
              .where((d) => d.nhomTrangThai == 'HOAN_TAT')
              .length;
          final soDaHuy = tatCaDon
              .where((d) => d.nhomTrangThai == 'DA_HUY')
              .length;

          return Column(
            children: [
              // Thanh lọc nhanh kèm số lượng từng tiến trình (đồng bộ 5 trạng thái với App Admin)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.teal.shade100),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _nutLocTrangThai(
                        'TAT_CA',
                        'Tất cả',
                        snapshot.hasData ? tatCaDon.length : null,
                      ),
                      _nutLocTrangThai(
                        'HIEU_LUC',
                        'Đã đặt',
                        snapshot.hasData ? soHieuLuc : null,
                      ),
                      _nutLocTrangThai(
                        'DA_CHECKIN',
                        'Đã lên xe',
                        snapshot.hasData ? soCheckIn : null,
                      ),
                      _nutLocTrangThai(
                        'HOAN_TAT',
                        'Hoàn tất',
                        snapshot.hasData ? soHoanTat : null,
                      ),
                      _nutLocTrangThai(
                        'DA_HUY',
                        'Đã hủy',
                        snapshot.hasData ? soDaHuy : null,
                      ),
                    ],
                  ),
                ),
              ),

              if (_laTaiKhoanQuanTri)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade400),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.amber.shade900,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bạn đang đăng nhập bằng tài khoản Quản trị/Điều hành trên App Khách hàng. Để quản lý Tour, duyệt tất cả đơn đặt chỗ, quét QR điểm danh và xem biểu đồ doanh thu, vui lòng mở ứng dụng EcoTour Admin (admin-android).',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(child: _xayDungNoiDungDanhSach(snapshot, tatCaDon)),
            ],
          );
        },
      ),
    );
  }

  Widget _xayDungNoiDungDanhSach(
    AsyncSnapshot<List<DatChoItemModel>> snapshot,
    List<DatChoItemModel> tatCaDon,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 12),
            Text('Đang tải danh sách đơn đặt tour...'),
          ],
        ),
      );
    }

    if (snapshot.hasError) {
      final laHetHan = snapshot.error is PhienHetHanException;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                laHetHan ? Icons.lock_outline : Icons.error_outline,
                size: 56,
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              Text(
                laHetHan
                    ? 'Vui lòng đăng nhập để xem đơn đặt chỗ'
                    : 'Không thể tải lịch sử đặt chỗ',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (laHetHan)
                    ElevatedButton.icon(
                      onPressed: () async {
                        final ok = await hienHopThoaiDangNhapTam(context);
                        if (!mounted) return;
                        if (ok) _taiDanhSachDon();
                      },
                      icon: const Icon(Icons.login),
                      label: const Text('Đăng nhập ngay'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: _taiDanhSachDon,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final dsDon = _boLocTrangThai == 'TAT_CA'
        ? tatCaDon
        : tatCaDon.where((d) => d.nhomTrangThai == _boLocTrangThai).toList();

    if (dsDon.isEmpty) {
      return RefreshIndicator(
        onRefresh: _lamMoiKeoXuong,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.22),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.airplane_ticket_outlined,
                  size: 64,
                  color: Colors.teal.shade200,
                ),
                const SizedBox(height: 12),
                Text(
                  _boLocTrangThai == 'TAT_CA'
                      ? 'Bạn chưa có đơn đặt tour nào'
                      : 'Không có đơn nào ở trạng thái "${_nhanTrangThai(_boLocTrangThai)}"',
                  style: const TextStyle(fontSize: 15, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _lamMoiKeoXuong,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
        itemCount: dsDon.length,
        itemBuilder: (context, i) => _theDonDat(dsDon[i]),
      ),
    );
  }

  Widget _theDonDat(DatChoItemModel d) {
    final daDanhGia = d.daDanhGia || _daDanhGiaIds.contains(d.id);
    return Card(
      elevation: 1.8,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: EcoNetworkImage(
                    imageUrl: d.anhTour ?? '',
                    width: 60,
                    height: 60,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              d.tenTour,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Builder(
                            builder: (_) {
                              final trangThaiHienThi = d.trangThaiHienThi;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _mauTrangThai(trangThaiHienThi)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _mauTrangThai(trangThaiHienThi),
                                  ),
                                ),
                                child: Text(
                                  _nhanTrangThai(trangThaiHienThi),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _mauTrangThai(trangThaiHienThi),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Mã vé: ${d.maVe}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.teal,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 16),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 15,
                  color: Colors.black54,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Ngày đi: ${ngayHienThi(d.ngayDi)} (${d.gioTapTrung})',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.group_outlined,
                  size: 15,
                  color: Colors.black54,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Khách: ${d.soNguoiLon} người lớn${d.soTreEm > 0 ? ", ${d.soTreEm} trẻ em" : ""}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.payment, size: 15, color: Colors.black54),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tổng tiền: ${dinhDangTienViet.format(d.tongTien)}'
                    '${d.tienGiam > 0 ? "  •  Giảm ${dinhDangTienViet.format(d.tienGiam)}${d.maKhuyenMai != null ? " (${d.maKhuyenMai})" : ""}" : ""}'
                    '${d.tienHoan > 0 ? "  •  Đã hoàn ${dinhDangTienViet.format(d.tienHoan)}" : ""}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 16),

            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (daDanhGia)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.teal.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 15, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            'Đã đánh giá',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.teal.shade800,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (d.coTheDanhGia)
                    TextButton.icon(
                      onPressed: () => _moManHinhDanhGia(d),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(
                        Icons.star_outline,
                        size: 16,
                        color: Colors.amber,
                      ),
                      label: const Text(
                        'Đánh giá',
                        style: TextStyle(color: Colors.teal),
                      ),
                    )
                  else if (!d.daHuy)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_clock_outlined,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              d.suatDaHoanTat && !d.daCheckIn
                                  ? 'Chưa điểm danh'
                                  : 'Đánh giá khi hoàn tất',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (d.coTheHuy)
                    TextButton.icon(
                      onPressed: _dangHuyIds.contains(d.id)
                          ? null
                          : () => _xacNhanHuyDon(d),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: _dangHuyIds.contains(d.id)
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.redAccent,
                              ),
                            )
                          : const Icon(
                              Icons.cancel_outlined,
                              size: 16,
                              color: Colors.redAccent,
                            ),
                      label: Text(
                        _dangHuyIds.contains(d.id) ? 'Đang hủy...' : 'Hủy vé',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  if (d.daHuy)
                    OutlinedButton.icon(
                      onPressed: () => _moVeQr(d),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.receipt_long, size: 16),
                      label: const Text('Xem chi tiết'),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () => _moVeQr(d),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.qr_code, size: 16),
                      label: const Text('Xem QR'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _moVeQr(DatChoItemModel d) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TicketQrScreen(datChoId: d.id, maVe: d.maVe, tenTour: d.tenTour),
      ),
    );
    if (!mounted) return;
    _taiDanhSachDon();
  }
}
