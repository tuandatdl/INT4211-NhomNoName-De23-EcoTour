import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../model/tour_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';
import '../auth/login_screen.dart';
import '../booking/suat_picker_screen.dart';
import '../notification/thong_bao_screen.dart';
import 'tour_detail_screen.dart';

class TourListScreen extends StatefulWidget {
  const TourListScreen({super.key});

  @override
  State<TourListScreen> createState() => _TourListScreenState();
}

class _TourListScreenState extends State<TourListScreen> {
  // Bắt buộc gán Future MỘT LẦN trong initState theo mục C.2.7
  late Future<List<TourModel>> _tuongLaiTour;
  // Giữ bản sao dữ liệu đã tải để lọc tức thì (kể cả khi mất mạng) và giữ danh sách cũ khi kéo làm mới lỗi
  List<TourModel>? _tatCaTourCache;
  final TextEditingController _timKiemController = TextEditingController();
  Timer? _debounce;

  // Các tiêu chí lọc & sắp xếp đa chiều
  String _khuVucChon = 'TAT_CA'; // 'TAT_CA', 'Cần Giờ', 'Vũng Tàu', 'Liên tuyến'
  int? _soNgayChon; // null (Tất cả), 1 (1 Ngày), 2 (2N1Đ)
  String _mucGiaChon = 'TAT_CA'; // 'TAT_CA', 'DUOI_600', 'TU_600_1000', 'TREN_1000'
  String _sapXepChon = 'MAC_DINH'; // 'MAC_DINH', 'GIA_TANG', 'GIA_GIAM', 'SAO_CAO'
  bool _moBoLocNangCao = false;
  bool _daDangNhap = false;
  int _soThongBaoChuaDoc = 0;

  static const String _prefSapXepKey = 'ecotour_sap_xep_tour';

  @override
  void initState() {
    super.initState();
    _tuongLaiTour = _taiTuMayChu();
    _kiemTraDangNhap();
    _khoiPhucTuyChonSapXep();
  }

  Future<void> _khoiPhucTuyChonSapXep() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefSapXepKey);
      const hopLe = {'MAC_DINH', 'GIA_TANG', 'GIA_GIAM', 'SAO_CAO'};
      if (saved != null && hopLe.contains(saved) && saved != _sapXepChon) {
        if (!mounted) return;
        _sapXepChon = saved;
        if (_tatCaTourCache != null) {
          _apDungBoLoc();
        } else {
          setState(() {});
        }
      }
    } catch (_) {}
  }

  Future<void> _luuTuyChonSapXep(String giaTri) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSapXepKey, giaTri);
    } catch (_) {}
  }

  Future<void> _kiemTraDangNhap() async {
    final loggedIn = await ApiService.daDangNhap();
    final chuaDoc = loggedIn ? await ApiService.laySoThongBaoChuaDoc() : 0;
    if (!mounted) return;
    setState(() {
      _daDangNhap = loggedIn;
      _soThongBaoChuaDoc = chuaDoc;
    });
  }

  Future<void> _moThongBao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ThongBaoScreen()),
    );
    if (mounted) _kiemTraDangNhap();
  }

  List<TourModel> _locVaSapXepCucBo(List<TourModel> nguon) {
    int? giaMin;
    int? giaMax;
    if (_mucGiaChon == 'DUOI_600') {
      giaMax = 599999;
    } else if (_mucGiaChon == 'TU_600_1000') {
      giaMin = 600000;
      giaMax = 1000000;
    } else if (_mucGiaChon == 'TREN_1000') {
      giaMin = 1000001;
    }

    var ds = List<TourModel>.from(nguon);
    if (_khuVucChon != 'TAT_CA') {
      ds = ds.where((t) => t.khuVuc == _khuVucChon).toList();
    }
    if (_soNgayChon != null && _soNgayChon! > 0) {
      ds = ds.where((t) => t.soNgay == _soNgayChon).toList();
    }
    if (giaMin != null) {
      ds = ds.where((t) => t.giaNguoiLon >= giaMin!).toList();
    }
    if (giaMax != null) {
      ds = ds.where((t) => t.giaNguoiLon <= giaMax!).toList();
    }
    final tk = _timKiemController.text.trim().toLowerCase();
    if (tk.isNotEmpty) {
      ds = ds
          .where(
            (t) =>
                t.ten.toLowerCase().contains(tk) ||
                t.moTa.toLowerCase().contains(tk) ||
                t.khuVuc.toLowerCase().contains(tk),
          )
          .toList();
    }

    switch (_sapXepChon) {
      case 'GIA_TANG':
        ds.sort((a, b) => a.giaNguoiLon.compareTo(b.giaNguoiLon));
        break;
      case 'GIA_GIAM':
        ds.sort((a, b) => b.giaNguoiLon.compareTo(a.giaNguoiLon));
        break;
      case 'SAO_CAO':
        ds.sort((a, b) => b.danhGiaSao.compareTo(a.danhGiaSao));
        break;
      case 'NGAY_DAI':
        ds.sort((a, b) => b.soNgay.compareTo(a.soNgay));
        break;
      default:
        ds.sort((a, b) => a.id.compareTo(b.id));
    }
    return ds;
  }

  Future<List<TourModel>> _taiTuMayChu() async {
    final ds = await ApiService.layDanhSachTour();
    _tatCaTourCache = ds;
    return _locVaSapXepCucBo(ds);
  }

  void _apDungBoLoc() {
    if (_tatCaTourCache != null) {
      setState(() {
        _tuongLaiTour = Future.value(_locVaSapXepCucBo(_tatCaTourCache!));
      });
    } else {
      _taiLai();
    }
  }

  void _taiLai() {
    _kiemTraDangNhap();
    setState(() {
      _tuongLaiTour = _taiTuMayChu();
    });
  }

  Future<void> _lamMoiKeoXuong() async {
    _kiemTraDangNhap();
    try {
      final ds = await ApiService.layDanhSachTour();
      _tatCaTourCache = ds;
      if (!mounted) return;
      setState(() {
        _tuongLaiTour = Future.value(_locVaSapXepCucBo(ds));
      });
    } catch (e) {
      if (!mounted) return;
      // Ca 5 Lab F8: Có dữ liệu cũ thì giữ nguyên danh sách, chỉ báo lỗi bằng SnackBar
      if (_tatCaTourCache != null && _tatCaTourCache!.isNotEmpty) {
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
          _tuongLaiTour = Future<List<TourModel>>.error(e);
        });
      }
    }
  }

  void _timKiemCoDebounce(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _apDungBoLoc();
    });
  }

  void _xoaTatCaBoLoc() {
    _debounce?.cancel();
    _timKiemController.clear();
    _khuVucChon = 'TAT_CA';
    _soNgayChon = null;
    _mucGiaChon = 'TAT_CA';
    _sapXepChon = 'MAC_DINH';
    _luuTuyChonSapXep('MAC_DINH');
    _apDungBoLoc();
  }

  int get _soBoLocNangCao {
    int count = 0;
    if (_soNgayChon != null) count++;
    if (_mucGiaChon != 'TAT_CA') count++;
    if (_sapXepChon != 'MAC_DINH') count++;
    return count;
  }

  bool get _dangCoBoLoc =>
      _khuVucChon != 'TAT_CA' ||
      _soBoLocNangCao > 0 ||
      _timKiemController.text.trim().isNotEmpty;

  Future<void> _xuLyNutTaiKhoan() async {
    if (_daDangNhap) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Đăng xuất tài khoản?'),
          content: const Text('Bạn muốn đăng xuất khỏi EcoTour?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Đăng xuất'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await ApiService.dangXuat();
    }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
        backgroundColor: Colors.white,
        side: BorderSide(
          color: dangChon ? Colors.teal : Colors.teal.shade100,
        ),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: dangChon ? FontWeight.bold : FontWeight.w500,
          color: dangChon ? Colors.teal.shade900 : Colors.black87,
        ),
        onSelected: (_) {
          _khuVucChon = giaTri;
          _apDungBoLoc();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EcoTour Cần Giờ – Vũng Tàu',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              'Khám phá du lịch sinh thái',
              style: TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Thông báo chuyến đi',
            onPressed: _moThongBao,
            icon: Badge(
              isLabelVisible: _soThongBaoChuaDoc > 0,
              label: Text(
                _soThongBaoChuaDoc > 99 ? '99+' : '$_soThongBaoChuaDoc',
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới danh sách tour',
            onPressed: _lamMoiKeoXuong,
          ),
          IconButton(
            icon: Icon(_daDangNhap ? Icons.logout : Icons.login),
            tooltip: _daDangNhap ? 'Đăng xuất' : 'Đăng nhập tài khoản',
            onPressed: _xuLyNutTaiKhoan,
          ),
        ],
      ),
      body: Column(
        children: [
          // Khối tìm kiếm & bộ lọc gọn gàng, có thể đóng/mở bộ lọc nâng cao
          Container(
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              border: Border(bottom: BorderSide(color: Colors.teal.shade100)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Ô tìm kiếm + nút bật tắt Bộ lọc nâng cao
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _timKiemController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Tìm Rừng Sác, Đảo Khỉ, Hồ Mây, tàu cao tốc...',
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon: const Icon(Icons.search, color: Colors.teal),
                          suffixIcon: _timKiemController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  tooltip: 'Xóa từ khóa',
                                  onPressed: () {
                                    _debounce?.cancel();
                                    _timKiemController.clear();
                                    _apDungBoLoc();
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 12,
                          ),
                        ),
                        onChanged: _timKiemCoDebounce,
                        onSubmitted: (_) {
                          _debounce?.cancel();
                          _apDungBoLoc();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () =>
                          setState(() => _moBoLocNangCao = !_moBoLocNangCao),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: (_moBoLocNangCao || _soBoLocNangCao > 0)
                              ? Colors.teal
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (_moBoLocNangCao || _soBoLocNangCao > 0)
                                ? Colors.teal
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune,
                              size: 19,
                              color: (_moBoLocNangCao || _soBoLocNangCao > 0)
                                  ? Colors.white
                                  : Colors.teal,
                            ),
                            if (_soBoLocNangCao > 0) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$_soBoLocNangCao',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 2. Hàng Chip lọc Khu vực
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chipKhuVuc('TAT_CA', 'Tất cả', Icons.public),
                      _chipKhuVuc('Cần Giờ', 'Cần Giờ', Icons.forest),
                      _chipKhuVuc('Vũng Tàu', 'Vũng Tàu', Icons.beach_access),
                      _chipKhuVuc(
                        'Liên tuyến',
                        'Liên tuyến Phà/Tàu',
                        Icons.directions_boat,
                      ),
                    ],
                  ),
                ),

                // 3. Hàng lọc nâng cao đóng/mở mượt
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: _moBoLocNangCao
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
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
                              DropdownMenuItem(
                                value: 2,
                                child: Text('Tour 2N1Đ'),
                              ),
                            ],
                            onChanged: (v) {
                              _soNgayChon = v;
                              _apDungBoLoc();
                            },
                          ),
                          const SizedBox(width: 8),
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
                                _apDungBoLoc();
                              }
                            },
                          ),
                          const SizedBox(width: 8),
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
                                _luuTuyChonSapXep(v);
                                _apDungBoLoc();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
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
                    child: Padding(
                      padding: const EdgeInsets.all(24),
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
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: Colors.black54),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _xoaTatCaBoLoc,
                            icon: const Icon(Icons.filter_alt_off),
                            label: const Text('Hiển thị tất cả các tour'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    // Thanh thống kê số lượng tour + xóa lọc nhanh
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      color: Colors.white,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${ds.length} tuyến tour sinh thái đang mở bán',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.teal.shade900,
                              ),
                            ),
                          ),
                          if (_dangCoBoLoc)
                            InkWell(
                              onTap: _xoaTatCaBoLoc,
                              borderRadius: BorderRadius.circular(12),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.filter_alt_off,
                                      size: 14,
                                      color: Colors.redAccent,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Xóa lọc',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _lamMoiKeoXuong,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                          itemCount: ds.length,
                          itemBuilder: (context, i) => _theTour(ds[i]),
                        ),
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
    final laLienTuyen = t.khuVuc == 'Liên tuyến';
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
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
            // Ảnh bìa tour kèm lớp gradient phủ & badge thông số
            Stack(
              children: [
                EcoNetworkImage(
                  imageUrl: t.anhUrl,
                  width: double.infinity,
                  height: 168,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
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
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: laLienTuyen
                              ? Colors.deepOrange.shade600.withValues(alpha: 0.92)
                              : Colors.teal.shade800.withValues(alpha: 0.92),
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
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 3),
                        Text(
                          t.soLuotDanhGia > 0
                              ? '${t.danhGiaSao.toStringAsFixed(1)} (${t.soLuotDanhGia})'
                              : t.danhGiaSao.toStringAsFixed(1),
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
                Positioned(
                  bottom: 8,
                  left: 12,
                  child: Text(
                    'Mã tuyến #${t.id}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.ten,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    t.moTa,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.35,
                    ),
                  ),
                  const Divider(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              dinhDangTienViet.format(t.giaNguoiLon),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.redAccent,
                              ),
                            ),
                            Text(
                              'Trẻ em: ${dinhDangTienViet.format(t.giaTreEm)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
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
                                      soNgay: t.soNgay,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.event_available, size: 15),
                              label: const Text('Đặt tour'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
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
