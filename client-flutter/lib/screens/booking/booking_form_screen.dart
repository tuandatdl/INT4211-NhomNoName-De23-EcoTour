import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../widgets/eco_widgets.dart';
import '../ticket/ticket_qr_screen.dart';
import 'dang_nhap_tam_dialog.dart';

class BookingFormScreen extends StatefulWidget {
  final SuatModel suat;
  final String tenTour;
  final int giaNguoiLon;
  final int giaTreEm;
  final int soNgay;

  const BookingFormScreen({
    super.key,
    required this.suat,
    required this.tenTour,
    required this.giaNguoiLon,
    required this.giaTreEm,
    this.soNgay = 1,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _maKmCtrl = TextEditingController();

  int _soNguoiLon = 1;
  int _soTreEm = 0;
  bool _dangGui = false;
  String _tenTaiKhoanDangNhap = '';
  String _sdtTaiKhoanDangNhap = '';
  int _phienBanTruongDoan = 0;

  // Khuyến mãi / mã ưu đãi khi đặt tour (tải động từ API /khuyen-mai)
  List<KhuyenMaiModel> _dsKhuyenMai = [];
  bool _dangTaiKm = true;
  bool _dangKiemTraKm = false;
  KhuyenMaiModel? _khuyenMaiChon;
  String? _loiKm;

  // Danh sách hành khách nhập trong Form
  List<HanhKhachModel> _dsHanhKhach = [];
  // Danh sách dịch vụ sinh thái đi kèm
  List<DichVuKemModel> _dsDichVu = [];
  bool _dangTaiDichVu = true;
  String? _loiDichVu;

  @override
  void dispose() {
    _maKmCtrl.dispose();
    super.dispose();
  }

  int get _gioiHanKhachDoan =>
      widget.suat.soChoConLai > 0 ? widget.suat.soChoConLai : 0;

  @override
  void initState() {
    super.initState();
    _dongBoDanhSachHanhKhach();
    _taiDichVuKem();
    _taiDanhSachKhuyenMai();
    _taiTenTaiKhoan();
  }

  Future<void> _taiDanhSachKhuyenMai() async {
    try {
      final ds = await ApiService.layDanhSachKhuyenMai();
      if (!mounted) return;
      setState(() {
        _dsKhuyenMai = ds;
        _dangTaiKm = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dsKhuyenMai = List<KhuyenMaiModel>.from(dsKhuyenMaiEcoTour);
        _dangTaiKm = false;
      });
    }
  }

  Future<void> _taiTenTaiKhoan() async {
    final loggedIn = await ApiService.daDangNhap();
    if (!loggedIn) return;
    final hoTen = (await ApiService.layTenNguoiDung()).trim();
    final sdt = (await ApiService.laySdtNguoiDung()).trim();
    if (!mounted || (hoTen.isEmpty && sdt.isEmpty)) return;
    setState(() {
      _tenTaiKhoanDangNhap = hoTen;
      _sdtTaiKhoanDangNhap = sdt;
      if (_dsHanhKhach.isNotEmpty) {
        bool daDien = false;
        if (hoTen.isNotEmpty && _dsHanhKhach.first.hoTen.isEmpty) {
          _dsHanhKhach.first.hoTen = hoTen;
          daDien = true;
        }
        if (sdt.isNotEmpty && (_dsHanhKhach.first.sdt ?? '').isEmpty) {
          _dsHanhKhach.first.sdt = sdt;
          daDien = true;
        }
        if (daDien) _phienBanTruongDoan++;
      }
    });
  }

  Future<void> _taiDichVuKem() async {
    try {
      final dv = await ApiService.layDanhSachDichVuKem();
      // Đưa các dịch vụ phù hợp với tuyến tour lên đầu danh sách
      dv.sort((a, b) {
        final pa = a.phuHopVoiTour(
          tenTour: widget.tenTour,
          soNgay: widget.soNgay,
        );
        final pb = b.phuHopVoiTour(
          tenTour: widget.tenTour,
          soNgay: widget.soNgay,
        );
        if (pa == pb) return a.id.compareTo(b.id);
        return pa ? -1 : 1;
      });
      if (!mounted) return;
      setState(() {
        _dsDichVu = dv;
        _dangTaiDichVu = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dangTaiDichVu = false;
        _loiDichVu = 'Không tải được dịch vụ kèm: $e';
      });
    }
  }

  /// Giữ lại thông tin đã nhập khi tăng/giảm số khách, chỉ thêm/bớt ô ở cuối mỗi nhóm.
  void _dongBoDanhSachHanhKhach() {
    final nguoiLonCu = _dsHanhKhach
        .where((k) => k.loaiVe == 'NGUOI_LON')
        .toList();
    final treEmCu = _dsHanhKhach.where((k) => k.loaiVe == 'TRE_EM').toList();

    final List<HanhKhachModel> moi = [];
    for (int i = 0; i < _soNguoiLon; i++) {
      moi.add(
        i < nguoiLonCu.length
            ? nguoiLonCu[i]
            : HanhKhachModel(
                hoTen: '',
                namSinh: null,
                sdt: '',
                loaiVe: 'NGUOI_LON',
              ),
      );
    }
    for (int i = 0; i < _soTreEm; i++) {
      moi.add(
        i < treEmCu.length
            ? treEmCu[i]
            : HanhKhachModel(
                hoTen: '',
                namSinh: null,
                sdt: '',
                loaiVe: 'TRE_EM',
              ),
      );
    }
    _dsHanhKhach = moi;
  }

  int get _tongTienVe =>
      (_soNguoiLon * widget.giaNguoiLon) + (_soTreEm * widget.giaTreEm);

  int get _tongTienDichVu {
    int sum = 0;
    for (final dv in _dsDichVu) {
      sum += dv.gia * dv.soLuong;
    }
    return sum;
  }

  int get _tongTienTamTinh => _tongTienVe + _tongTienDichVu;

  String? get _maKhuyenMaiHopLe {
    final km = _khuyenMaiChon;
    if (km == null) return null;
    final loi = km.kiemTraDieuKien(
      tongGoc: _tongTienTamTinh,
      tongKhach: _soNguoiLon + _soTreEm,
    );
    return loi == null ? km.ma : null;
  }

  int get _tienGiamTamTinh {
    final km = _khuyenMaiChon;
    if (km == null) return 0;
    return km.tinhTienGiam(
      tongGoc: _tongTienTamTinh,
      tongKhach: _soNguoiLon + _soTreEm,
    );
  }

  int get _tongSauKhuyenMai =>
      (_tongTienTamTinh - _tienGiamTamTinh).clamp(0, _tongTienTamTinh);

  Future<void> _apDungMaKmTuOInput() async {
    final code = _maKmCtrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _khuyenMaiChon = null;
        _loiKm = null;
      });
      return;
    }

    setState(() {
      _dangKiemTraKm = true;
      _loiKm = null;
    });
    try {
      final km = await ApiService.kiemTraMaKhuyenMai(
        maKhuyenMai: code,
        tongGoc: _tongTienTamTinh,
        tongKhach: _soNguoiLon + _soTreEm,
      );
      if (!mounted) return;
      setState(() {
        _dangKiemTraKm = false;
        _khuyenMaiChon = km;
        _maKmCtrl.text = km.ma;
        _loiKm = null;
        final idx = _dsKhuyenMai.indexWhere((e) => e.ma == km.ma);
        if (idx >= 0) {
          _dsKhuyenMai[idx] = km;
        } else {
          _dsKhuyenMai = [km, ..._dsKhuyenMai];
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dangKiemTraKm = false;
        _loiKm = e.toString();
      });
    }
  }

  void _chonHoacBoVoucher(KhuyenMaiModel km) {
    if (_khuyenMaiChon?.ma == km.ma) {
      setState(() {
        _khuyenMaiChon = null;
        _maKmCtrl.clear();
        _loiKm = null;
      });
      return;
    }
    final loi = km.kiemTraDieuKien(
      tongGoc: _tongTienTamTinh,
      tongKhach: _soNguoiLon + _soTreEm,
    );
    setState(() {
      if (loi != null) {
        _loiKm = loi;
      } else {
        _khuyenMaiChon = km;
        _maKmCtrl.text = km.ma;
        _loiKm = null;
      }
    });
  }

  Future<void> _xacNhanDatCho() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng kiểm tra lại các trường thông tin hành khách chưa hợp lệ!',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _dangGui = true);

    try {
      final dsHanhKhachGui = _dsHanhKhach.asMap().entries.map((entry) {
        final idx = entry.key;
        final hk = entry.value;
        final ten = hk.hoTen.trim();
        return HanhKhachModel(
          hoTen: ten.isNotEmpty ? ten : 'Hành khách #${idx + 1}',
          namSinh: hk.namSinh,
          sdt: hk.sdt,
          loaiVe: hk.loaiVe,
        );
      }).toList();

      // POST /dat-cho: máy chủ khóa dòng suất (FOR UPDATE), kiểm tra chỗ và tính tiền
      final don = await ApiService.taoDatCho(
        suatId: widget.suat.id,
        dsHanhKhach: dsHanhKhachGui,
        dsDichVu: _dsDichVu,
        maKhuyenMai: _maKhuyenMaiHopLe,
      );

      if (!mounted) return;
      setState(() => _dangGui = false);

      // Đồng bộ thông báo đặt tour mới ra thanh trạng thái Android (nếu đang bật quyền)
      ApiService.laySoThongBaoChuaDoc();

      final maVe = don['ma_ve']?.toString() ?? '';
      final datChoId = soNguyen(don['id']);
      final tongTienMayChu = soNguyen(don['tong_tien']);
      final tienGiamMayChu = soNguyen(don['tien_giam']);

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Expanded(child: Text('Đặt Tour Thành Công!')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mã vé điện tử: $maVe',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 8),
              Text('Tổng tiền: ${dinhDangTienViet.format(tongTienMayChu)}'),
              if (tienGiamMayChu > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Đã áp dụng khuyến mãi: -${dinhDangTienViet.format(tienGiamMayChu)}',
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),
              ],
              const SizedBox(height: 6),
              Text('Số khách: $_soNguoiLon người lớn, $_soTreEm trẻ em'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, true);
              },
              child: const Text('Đóng'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TicketQrScreen(
                      datChoId: datChoId,
                      maVe: maVe,
                      tenTour: widget.tenTour,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.qr_code),
              label: const Text('Xem Vé QR'),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _dangGui = false);

      if (e.maLoi == 409) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange, size: 28),
                SizedBox(width: 8),
                Text('Không đủ chỗ'),
              ],
            ),
            content: Text(e.thongBao),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Chọn suất khác'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.thongBao),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } on PhienHetHanException {
      if (!mounted) return;
      setState(() => _dangGui = false);
      final daDangNhap = await hienHopThoaiDangNhapTam(context);
      if (!mounted) return;
      if (daDangNhap) {
        _taiTenTaiKhoan();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã đăng nhập! Bấm Xác nhận đặt chỗ để hoàn tất'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangGui = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi kết nối máy chủ: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tongKhach = _soNguoiLon + _soTreEm;
    final conChoHopLe = _gioiHanKhachDoan > 0 && tongKhach <= _gioiHanKhachDoan;

    return Scaffold(
      appBar: AppBar(title: const Text('Đặt Tour & Hành Khách')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Thông tin suất đã chọn (đã định dạng ngày dd/MM/yyyy chuẩn)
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
                    widget.tenTour,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.5,
                      color: Colors.teal.shade900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 15,
                        color: Colors.teal,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Khởi hành: ${ngayHienThi(widget.suat.ngayDi)} lúc ${widget.suat.gioTapTrung}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 15,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.suat.diemTapTrung,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Số chỗ còn nhận: $_gioiHanKhachDoan / ${widget.suat.soCho} chỗ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _gioiHanKhachDoan > 0
                          ? Colors.green.shade800
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            const EcoSectionHeader(
              icon: Icons.groups,
              title: '1. Chọn số lượng hành khách',
            ),
            const SizedBox(height: 8),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Người lớn (từ 12 tuổi)',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                dinhDangTienViet.format(widget.giaNguoiLon),
                                style: const TextStyle(
                                  color: Colors.teal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _soNguoiLon > 1
                                  ? () {
                                      setState(() {
                                        _soNguoiLon--;
                                        _dongBoDanhSachHanhKhach();
                                      });
                                    }
                                  : null,
                            ),
                            Text(
                              '$_soNguoiLon',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.teal,
                              ),
                              onPressed: tongKhach < _gioiHanKhachDoan
                                  ? () {
                                      setState(() {
                                        _soNguoiLon++;
                                        _dongBoDanhSachHanhKhach();
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Trẻ em (dưới 12 tuổi)',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                dinhDangTienViet.format(widget.giaTreEm),
                                style: const TextStyle(
                                  color: Colors.teal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _soTreEm > 0
                                  ? () {
                                      setState(() {
                                        _soTreEm--;
                                        _dongBoDanhSachHanhKhach();
                                      });
                                    }
                                  : null,
                            ),
                            Text(
                              '$_soTreEm',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.teal,
                              ),
                              onPressed: tongKhach < _gioiHanKhachDoan
                                  ? () {
                                      setState(() {
                                        _soTreEm++;
                                        _dongBoDanhSachHanhKhach();
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),
            const EcoSectionHeader(
              icon: Icons.badge_outlined,
              title: '2. Khai báo danh sách hành khách',
            ),
            const SizedBox(height: 8),

            ..._dsHanhKhach.asMap().entries.map((entry) {
              final index = entry.key;
              final hk = entry.value;
              final laNguoiLon = hk.loaiVe == 'NGUOI_LON';

              return Card(
                key: index == 0
                    ? ValueKey('truong_doan_$_phienBanTruongDoan')
                    : ObjectKey(hk),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Khách #${index + 1}: ${laNguoiLon ? "Người lớn" : "Trẻ em"}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: laNguoiLon
                                  ? Colors.teal
                                  : Colors.orange.shade800,
                            ),
                          ),
                          if (index == 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.teal.shade200),
                              ),
                              child: Text(
                                'Trưởng đoàn',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.teal.shade900,
                                ),
                              ),
                            ),
                          if (index == 0 &&
                              (_tenTaiKhoanDangNhap.isNotEmpty ||
                                  _sdtTaiKhoanDangNhap.isNotEmpty))
                            ActionChip(
                              avatar: const Icon(Icons.auto_fix_high, size: 14),
                              label: const Text(
                                'Điền từ tài khoản',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                setState(() {
                                  if (_tenTaiKhoanDangNhap.isNotEmpty) {
                                    hk.hoTen = _tenTaiKhoanDangNhap;
                                  }
                                  if (_sdtTaiKhoanDangNhap.isNotEmpty) {
                                    hk.sdt = _sdtTaiKhoanDangNhap;
                                  }
                                  _phienBanTruongDoan++;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: hk.hoTen,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          hintText: 'Tùy chọn',
                          prefixIcon: Icon(Icons.person_outline),
                          isDense: true,
                        ),
                        validator: (val) {
                          final raw = (val ?? '').trim();
                          if (raw.isEmpty) return null;
                          if (raw.length < 2) {
                            return 'Họ tên tối thiểu 2 ký tự';
                          }
                          return null;
                        },
                        onChanged: (val) => hk.hoTen = val.trim(),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              initialValue:
                                  (hk.namSinh == null || hk.namSinh == 0)
                                  ? ''
                                  : hk.namSinh.toString(),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Năm sinh',
                                hintText: 'Tùy chọn',
                                prefixIcon: Icon(Icons.calendar_month),
                                isDense: true,
                              ),
                              validator: (val) {
                                final raw = (val ?? '').trim();
                                if (raw.isEmpty) return null;
                                final nam = int.tryParse(raw);
                                if (nam == null ||
                                    nam < 1920 ||
                                    nam > DateTime.now().year) {
                                  return 'Năm sinh không hợp lệ';
                                }
                                if (laNguoiLon &&
                                    (DateTime.now().year - nam < 12)) {
                                  return 'Người lớn >= 12 tuổi';
                                }
                                if (!laNguoiLon &&
                                    (DateTime.now().year - nam >= 12)) {
                                  return 'Trẻ em < 12 tuổi';
                                }
                                return null;
                              },
                              onChanged: (val) {
                                final raw = val.trim();
                                hk.namSinh = raw.isEmpty
                                    ? null
                                    : int.tryParse(raw);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue: hk.sdt,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Số điện thoại',
                                hintText: 'Tùy chọn',
                                prefixIcon: Icon(Icons.phone_outlined),
                                isDense: true,
                              ),
                              validator: (val) {
                                final raw = (val ?? '').trim().replaceAll(
                                  RegExp(r'[\s.-]'),
                                  '',
                                );
                                if (raw.isEmpty) return null;
                                if (!RegExp(r'^(0|\+84)[0-9]{9}$')
                                    .hasMatch(raw)) {
                                  return 'SĐT gồm 10 số (0... hoặc +84...)';
                                }
                                return null;
                              },
                              onChanged: (val) => hk.sdt = val.trim(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 18),
            const EcoSectionHeader(
              icon: Icons.add_shopping_cart_outlined,
              title: '3. Dịch vụ sinh thái kèm theo',
            ),
            const SizedBox(height: 8),

            if (_dangTaiDichVu)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loiDichVu != null)
              Card(
                color: Colors.orange.shade50,
                child: ListTile(
                  leading: const Icon(Icons.cloud_off, color: Colors.orange),
                  title: Text(
                    _loiDichVu!,
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      setState(() {
                        _dangTaiDichVu = true;
                        _loiDichVu = null;
                      });
                      _taiDichVuKem();
                    },
                    child: const Text('Thử lại'),
                  ),
                ),
              )
            else
              ..._dsDichVu.map((dv) {
                final deXuat = dv.phuHopVoiTour(
                  tenTour: widget.tenTour,
                  soNgay: widget.soNgay,
                );
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: dv.soLuong > 0
                          ? Colors.teal
                          : (deXuat
                                ? Colors.teal.shade100
                                : Colors.grey.shade200),
                      width: dv.soLuong > 0 ? 1.5 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (deXuat)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 3),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Đề xuất cho tuyến này',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal.shade800,
                                      ),
                                    ),
                                  ),
                                ),
                              Text(
                                dv.ten,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${dinhDangTienViet.format(dv.gia)} / ${dv.donVi}',
                                style: const TextStyle(
                                  color: Colors.teal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: dv.soLuong > 0
                                  ? () => setState(() => dv.soLuong--)
                                  : null,
                            ),
                            Text(
                              '${dv.soLuong}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.teal,
                              ),
                              onPressed: () => setState(() => dv.soLuong++),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 18),
            const EcoSectionHeader(
              icon: Icons.local_offer_outlined,
              title: '4. Khuyến mãi & Mã ưu đãi',
            ),
            const SizedBox(height: 8),
            _xayDungKhoiKhuyenMai(tongKhach),

            const SizedBox(height: 18),
            const ChinhSachHoanHuyBox(gonNhe: true),
            const SizedBox(height: 16),
          ],
        ),
      ),

      // Thanh tổng chi phí & nút xác nhận ghim cố định ở đáy
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vé ($tongKhach khách)${_tongTienDichVu > 0 ? " + Dịch vụ" : ""}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        if (_tienGiamTamTinh > 0)
                          Text(
                            'Ưu đãi (${_khuyenMaiChon!.ma}): -${dinhDangTienViet.format(_tienGiamTamTinh)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (_tienGiamTamTinh > 0)
                        Text(
                          dinhDangTienViet.format(_tongTienTamTinh),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      Text(
                        dinhDangTienViet.format(_tongSauKhuyenMai),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (_dangGui || !conChoHopLe) ? null : _xacNhanDatCho,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  icon: _dangGui
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _dangGui
                        ? 'ĐANG GỬI XÁC NHẬN...'
                        : (!conChoHopLe
                              ? 'SUẤT ĐÃ HẾT CHỖ'
                              : 'XÁC NHẬN ĐẶT CHỖ'),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _xayDungKhoiKhuyenMai(int tongKhach) {
    final loiHienTai = _khuyenMaiChon?.kiemTraDieuKien(
      tongGoc: _tongTienTamTinh,
      tongKhach: tongKhach,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _maKmCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Nhập mã ưu đãi (VD: ECOTOUR10)',
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(
                        Icons.confirmation_number_outlined,
                        color: Colors.teal,
                      ),
                      isDense: true,
                      suffixIcon: _khuyenMaiChon != null
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              tooltip: 'Bỏ mã khuyến mãi',
                              onPressed: () {
                                setState(() {
                                  _khuyenMaiChon = null;
                                  _maKmCtrl.clear();
                                  _loiKm = null;
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _dangKiemTraKm ? null : _apDungMaKmTuOInput,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                  child: Text(_dangKiemTraKm ? 'Đang kiểm...' : 'Áp dụng'),
                ),
              ],
            ),
            if (_loiKm != null) ...[
              const SizedBox(height: 8),
              Text(
                _loiKm!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12.5),
              ),
            ] else if (loiHienTai != null) ...[
              const SizedBox(height: 8),
              Text(
                'Lưu ý: $loiHienTai',
                style: const TextStyle(color: Colors.orange, fontSize: 12.5),
              ),
            ] else if (_khuyenMaiChon != null && _tienGiamTamTinh > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Đã áp dụng ${_khuyenMaiChon!.ma} • Tiết kiệm ${dinhDangTienViet.format(_tienGiamTamTinh)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Chọn nhanh voucher ưu đãi hiện có:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            if (_dangTaiKm)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_dsKhuyenMai.isEmpty)
              const Text(
                'Hiện chưa có voucher ưu đãi mở tự động. Bạn vẫn có thể nhập mã riêng ở trên.',
                style: TextStyle(fontSize: 12.5, color: Colors.black54),
              )
            else
              SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _dsKhuyenMai.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final km = _dsKhuyenMai[idx];
                    final dangChon = _khuyenMaiChon?.ma == km.ma;
                    final duDieuKien =
                        km.kiemTraDieuKien(
                          tongGoc: _tongTienTamTinh,
                          tongKhach: tongKhach,
                        ) ==
                        null;

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _chonHoacBoVoucher(km),
                      child: Container(
                        width: 205,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: dangChon
                              ? Colors.teal.shade50
                              : (duDieuKien
                                    ? Colors.white
                                    : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: dangChon
                                ? Colors.teal
                                : (duDieuKien
                                      ? Colors.teal.shade100
                                      : Colors.grey.shade300),
                            width: dangChon ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: dangChon
                                        ? Colors.teal
                                        : (duDieuKien
                                              ? Colors.orange.shade100
                                              : Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    km.ma,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: dangChon
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                Icon(
                                  dangChon
                                      ? Icons.check_circle
                                      : (duDieuKien
                                            ? Icons.add_circle_outline
                                            : Icons.lock_outline),
                                  size: 17,
                                  color: dangChon
                                      ? Colors.teal
                                      : (duDieuKien
                                            ? Colors.teal
                                            : Colors.grey),
                                ),
                              ],
                            ),
                            Text(
                              km.tieuDe,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: duDieuKien
                                    ? Colors.black87
                                    : Colors.black45,
                              ),
                            ),
                            Text(
                              km.moTa,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
