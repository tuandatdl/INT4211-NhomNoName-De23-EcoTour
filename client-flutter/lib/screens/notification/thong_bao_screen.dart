import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../services/notification_permission_service.dart';
import '../booking/dang_nhap_tam_dialog.dart';
import '../danhgia/danh_gia_screen.dart';
import '../ticket/ticket_qr_screen.dart';

/// Màn hình Thông báo cập nhật hành trình chuyến đi của khách hàng:
/// theo dõi liên tục từ lúc đặt chỗ -> điểm danh -> khởi hành -> hoàn tất hoặc hủy.
class ThongBaoScreen extends StatefulWidget {
  const ThongBaoScreen({super.key});

  @override
  State<ThongBaoScreen> createState() => _ThongBaoScreenState();
}

class _ThongBaoScreenState extends State<ThongBaoScreen>
    with WidgetsBindingObserver {
  late Future<DanhSachThongBaoModel> _tuongLaiThongBao;
  List<ThongBaoModel> _dsHienTai = [];
  String _boLoc = 'TAT_CA'; // 'TAT_CA', 'CHUA_DOC', 'HOAN_TAT', 'DA_HUY'
  bool _dangDocTatCa = false;
  final Set<int> _daDanhGiaDatChoIds = {};
  TrangThaiQuyenThongBao? _quyenThongBao;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tuongLaiThongBao = _taiDuLieu();
    _kiemTraQuyenThongBao();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _kiemTraQuyenThongBao();
    }
  }

  Future<void> _kiemTraQuyenThongBao() async {
    final trangThai = await NotificationPermissionService.layTrangThai();
    if (!mounted) return;
    setState(() {
      _quyenThongBao = trangThai;
    });
  }

  Future<void> _batQuyenThongBao() async {
    final trangThai = await NotificationPermissionService.batHoacMoCaiDat();
    if (!mounted) return;
    setState(() {
      if (trangThai != null) _quyenThongBao = trangThai;
    });
  }

  Future<DanhSachThongBaoModel> _taiDuLieu() async {
    final kq = await ApiService.layDanhSachThongBao();
    if (mounted) {
      setState(() {
        _dsHienTai = List<ThongBaoModel>.from(kq.duLieu);
      });
    } else {
      _dsHienTai = List<ThongBaoModel>.from(kq.duLieu);
    }
    return kq;
  }

  void _taiLai() {
    setState(() {
      _tuongLaiThongBao = _taiDuLieu();
    });
  }

  Future<void> _lamMoiKeoXuong() async {
    try {
      final kq = await ApiService.layDanhSachThongBao();
      if (!mounted) return;
      setState(() {
        _dsHienTai = List<ThongBaoModel>.from(kq.duLieu);
        _tuongLaiThongBao = Future.value(kq);
      });
    } catch (e) {
      if (!mounted) return;
      if (_dsHienTai.isNotEmpty && e is! PhienHetHanException) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('$e'),
              backgroundColor: Colors.redAccent,
            ),
          );
      } else {
        setState(() {
          _tuongLaiThongBao = Future<DanhSachThongBaoModel>.error(e);
        });
      }
    }
  }

  Future<void> _danhDauDocTatCa() async {
    if (_dangDocTatCa) return;
    final coChuaDoc = _dsHienTai.any((tb) => !tb.daDoc);
    if (!coChuaDoc) return;

    setState(() => _dangDocTatCa = true);
    try {
      await ApiService.danhDauDocTatCaThongBao();
      if (!mounted) return;
      setState(() {
        for (final tb in _dsHienTai) {
          tb.daDoc = true;
        }
        _tuongLaiThongBao = Future.value(
          DanhSachThongBaoModel(duLieu: _dsHienTai, soChuaDoc: 0),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã đánh dấu đọc tất cả thông báo'),
          backgroundColor: Colors.teal,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật trạng thái đọc: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _dangDocTatCa = false);
      }
    }
  }

  Future<void> _moChiTietThongBao(ThongBaoModel tb) async {
    if (!tb.daDoc) {
      setState(() {
        tb.daDoc = true;
      });
      try {
        await ApiService.danhDauDaDocThongBao(tb.id);
      } catch (_) {}
    }

    if (!mounted) return;
    if (tb.datChoId != null && (tb.maVe ?? '').isNotEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketQrScreen(
            datChoId: tb.datChoId!,
            maVe: tb.maVe!,
            tenTour: tb.tenTour ?? tb.tieuDe,
          ),
        ),
      );
      if (mounted) _taiLai();
    }
  }

  Future<void> _moDanhGiaNhanh(ThongBaoModel tb) async {
    final donTam = tb.taoDonTamDeDanhGia();
    if (donTam == null) return;
    if (!tb.daDoc) {
      setState(() => tb.daDoc = true);
      try {
        await ApiService.danhDauDaDocThongBao(tb.id);
      } catch (_) {}
    }
    if (!mounted) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DanhGiaScreen(don: donTam)),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() => _daDanhGiaDatChoIds.add(donTam.id));
      _taiLai();
    }
  }

  _ThongBaoStyle _kieuTheoLoai(String loai) {
    switch (loai) {
      case 'DAT_CHO':
        return _ThongBaoStyle(
          icon: Icons.confirmation_number_outlined,
          mau: const Color(0xFF00796B),
          nen: Colors.teal.shade50,
          nhan: 'ĐÃ ĐẶT CHỖ',
        );
      case 'DA_CHECKIN':
        return _ThongBaoStyle(
          icon: Icons.qr_code_scanner,
          mau: Colors.blue.shade700,
          nen: Colors.blue.shade50,
          nhan: 'ĐÃ LÊN XE / TÀU',
        );
      case 'KHOI_HANH':
        return _ThongBaoStyle(
          icon: Icons.directions_boat_outlined,
          mau: Colors.orange.shade800,
          nen: Colors.orange.shade50,
          nhan: 'ĐANG KHỞI HÀNH',
        );
      case 'HOAN_TAT':
        return _ThongBaoStyle(
          icon: Icons.task_alt_rounded,
          mau: Colors.green.shade700,
          nen: Colors.green.shade50,
          nhan: 'HOÀN TẤT',
        );
      case 'DA_HUY':
        return _ThongBaoStyle(
          icon: Icons.cancel_outlined,
          mau: Colors.red.shade700,
          nen: Colors.red.shade50,
          nhan: 'ĐÃ HỦY',
        );
      default:
        return _ThongBaoStyle(
          icon: Icons.notifications_active_outlined,
          mau: Colors.teal.shade700,
          nen: Colors.teal.shade50,
          nhan: 'CẬP NHẬT',
        );
    }
  }

  String _dinhDangThoiGian(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    final local = d.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    return '$hh:$mm · $dd/$mo/${local.year}';
  }

  Widget _chipLoc(String ma, String nhan, int? soLuong) {
    final dangChon = _boLoc == ma;
    final text = soLuong != null ? '$nhan ($soLuong)' : nhan;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(text),
        selected: dangChon,
        selectedColor: Colors.teal.shade100,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: dangChon ? FontWeight.bold : FontWeight.w500,
          color: dangChon ? Colors.teal.shade900 : Colors.black87,
        ),
        onSelected: (_) => setState(() => _boLoc = ma),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final soChuaDoc = _dsHienTai.where((e) => !e.daDoc).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông Báo Chuyến Đi'),
        actions: [
          if (soChuaDoc > 0)
            TextButton.icon(
              onPressed: _dangDocTatCa ? null : _danhDauDocTatCa,
              icon: _dangDocTatCa
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.done_all, color: Colors.white, size: 18),
              label: const Text(
                'Đọc hết',
                style: TextStyle(color: Colors.white, fontSize: 12.5),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại thông báo',
            onPressed: _taiLai,
          ),
        ],
      ),
      body: FutureBuilder<DanhSachThongBaoModel>(
        future: _tuongLaiThongBao,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              _dsHienTai.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          }

          if (snapshot.hasError && _dsHienTai.isEmpty) {
            final err = snapshot.error;
            if (err is PhienHetHanException) {
              return _trangThaiRong(
                icon: Icons.notifications_paused_outlined,
                title: 'Đăng nhập để xem thông báo',
                subtitle:
                    'Nhận cập nhật tức thì khi chuyến đi của bạn được xác nhận, điểm danh, khởi hành, hoàn tất hoặc hủy.',
                actionLabel: 'Đăng nhập ngay',
                onAction: () async {
                  final ok = await hienHopThoaiDangNhapTam(context);
                  if (!mounted) return;
                  if (ok) _taiLai();
                },
              );
            }
            return _trangThaiRong(
              icon: Icons.cloud_off,
              title: 'Không tải được thông báo',
              subtitle: '$err',
              actionLabel: 'Thử lại',
              onAction: _taiLai,
            );
          }

          final tatCa = _dsHienTai;
          final demChuaDoc = tatCa.where((e) => !e.daDoc).length;
          final demHoanTat = tatCa.where((e) => e.laHoanTat).length;
          final demDaHuy = tatCa.where((e) => e.laDaHuy).length;

          final dsLoc = tatCa.where((tb) {
            switch (_boLoc) {
              case 'CHUA_DOC':
                return !tb.daDoc;
              case 'HOAN_TAT':
                return tb.laHoanTat;
              case 'DA_HUY':
                return tb.laDaHuy;
              default:
                return true;
            }
          }).toList();

          return Column(
            children: [
              // Thanh lọc nhanh theo trạng thái thông báo
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                      _chipLoc('TAT_CA', 'Tất cả', tatCa.length),
                      _chipLoc('CHUA_DOC', 'Chưa đọc', demChuaDoc),
                      _chipLoc('HOAN_TAT', 'Hoàn tất', demHoanTat),
                      _chipLoc('DA_HUY', 'Đã hủy', demDaHuy),
                    ],
                  ),
                ),
              ),

              if (_quyenThongBao != null &&
                  (!_quyenThongBao!.enabled ||
                      !_quyenThongBao!.permissionGranted))
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    border: Border(
                      bottom: BorderSide(color: Colors.amber.shade200),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        color: Colors.amber.shade900,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Quyền thông báo trên thiết bị đang tắt. Bật để nhận cập nhật lịch trình kịp thời.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.amber.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _batQuyenThongBao,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.teal.shade900,
                          backgroundColor: Colors.amber.shade200,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text(
                          'Bật ngay',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: _lamMoiKeoXuong,
                  child: dsLoc.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 60),
                            _trangThaiRong(
                              icon: Icons.notifications_none_rounded,
                              title: _boLoc == 'TAT_CA'
                                  ? 'Chưa có thông báo nào'
                                  : 'Không có thông báo thuộc mục này',
                              subtitle:
                                  'Mọi cập nhật hành trình từ lúc đặt vé, check-in, khởi hành đến hoàn tất hoặc hủy đều sẽ hiển thị tại đây.',
                              actionLabel: _boLoc != 'TAT_CA'
                                  ? 'Xem tất cả'
                                  : null,
                              onAction: _boLoc != 'TAT_CA'
                                  ? () => setState(() => _boLoc = 'TAT_CA')
                                  : null,
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                          itemCount: dsLoc.length,
                          itemBuilder: (context, index) {
                            final tb = dsLoc[index];
                            return _theThongBao(tb);
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _theThongBao(ThongBaoModel tb) {
    final style = _kieuTheoLoai(tb.loai);
    final chuaDoc = !tb.daDoc;
    final daDanhGia =
        tb.daDanhGia ||
        (tb.datChoId != null && _daDanhGiaDatChoIds.contains(tb.datChoId));
    final hienNutDanhGia = tb.coTheDanhGia && !daDanhGia;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: chuaDoc ? const Color(0xFFF1FBF9) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: chuaDoc ? Colors.teal.shade300 : Colors.grey.shade200,
          width: chuaDoc ? 1.2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _moChiTietThongBao(tb),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Biểu tượng nổi bật theo giai đoạn hành trình
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.mau,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            tb.tieuDe,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: chuaDoc
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        if (chuaDoc)
                          Container(
                            margin: const EdgeInsets.only(left: 6, top: 4),
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: style.nen,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: style.mau.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            style.nhan,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: style.mau,
                            ),
                          ),
                        ),
                        if ((tb.maVe ?? '').isNotEmpty)
                          Text(
                            tb.maVe!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.teal.shade800,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tb.noiDung,
                      style: const TextStyle(
                        fontSize: 13.2,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                    if ((tb.ngayDi ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 13,
                            color: Colors.black45,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Ngày đi: ${ngayHienThi(tb.ngayDi!)}${(tb.gioTapTrung ?? '').isNotEmpty ? " (${tb.gioTapTrung})" : ""}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _dinhDangThoiGian(tb.taoLuc),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.black45,
                          ),
                        ),
                        if (hienNutDanhGia)
                          OutlinedButton.icon(
                            onPressed: () => _moDanhGiaNhanh(tb),
                            icon: const Icon(
                              Icons.star_rate_rounded,
                              size: 16,
                              color: Colors.amber,
                            ),
                            label: const Text(
                              'Đánh giá chuyến đi',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.teal.shade800,
                              side: BorderSide(color: Colors.teal.shade300),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                          )
                        else if (tb.datChoId != null &&
                            (tb.maVe ?? '').isNotEmpty)
                          Text(
                            'Xem vé QR →',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.teal.shade700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trangThaiRong({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: Colors.teal),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThongBaoStyle {
  final IconData icon;
  final Color mau;
  final Color nen;
  final String nhan;

  const _ThongBaoStyle({
    required this.icon,
    required this.mau,
    required this.nen,
    required this.nhan,
  });
}
