import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/tour_model.dart';

/// Định dạng tiền tệ VNĐ thống nhất trên toàn ứng dụng.
final NumberFormat dinhDangTienViet = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: 'đ',
);

/// Bảng 4 mốc chính sách hoàn tiền đồng bộ với bảng `chinh_sach_huy` ở Backend.
const List<({String thoiGian, String mucHoan, Color mau})> chinhSachHoanHuyMoc = [
  (thoiGian: 'Trước giờ đi từ 72 giờ trở lên', mucHoan: 'Hoàn 100%', mau: Colors.green),
  (thoiGian: 'Trước giờ đi từ 48 giờ đến dưới 72 giờ', mucHoan: 'Hoàn 70%', mau: Colors.teal),
  (thoiGian: 'Trước giờ đi từ 24 giờ đến dưới 48 giờ', mucHoan: 'Hoàn 50%', mau: Colors.orange),
  (thoiGian: 'Dưới 24 giờ trước giờ khởi hành', mucHoan: 'Không hoàn (0%)', mau: Colors.redAccent),
];

/// Ảnh mạng có spinner tải, tự fallback sang ảnh sinh thái dự phòng nếu link lỗi.
class EcoNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;

  const EcoNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.landscape,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim().isNotEmpty ? imageUrl.trim() : anhSinhThaiDuPhong;
    return SizedBox(
      width: width,
      height: height,
      child: Image.network(
        url,
        fit: fit,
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
          fit: fit,
          errorBuilder: (ctx2, err2, stack2) => Container(
            color: Colors.teal.shade100,
            child: Center(
              child: Icon(
                fallbackIcon,
                size: 44,
                color: Colors.teal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bảng hiển thị 4 mốc chính sách hoàn hủy tour minh bạch.
class ChinhSachHoanHuyBox extends StatelessWidget {
  final bool gonNhe;

  const ChinhSachHoanHuyBox({super.key, this.gonNhe = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(gonNhe ? 10 : 12),
      decoration: BoxDecoration(
        color: Colors.teal.shade50.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.policy_outlined, size: 17, color: Colors.teal.shade800),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Chính sách hoàn hủy tự động',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: gonNhe ? 12.5 : 13.5,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...chinhSachHoanHuyMoc.map(
            (moc) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '• ${moc.thoiGian}',
                      style: TextStyle(
                        fontSize: gonNhe ? 11.5 : 12.5,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    moc.mucHoan,
                    style: TextStyle(
                      fontSize: gonNhe ? 11.5 : 12.5,
                      fontWeight: FontWeight.bold,
                      color: moc.mau,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiêu đề mục đồng bộ cho các màn hình.
class EcoSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const EcoSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.teal.shade800),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
