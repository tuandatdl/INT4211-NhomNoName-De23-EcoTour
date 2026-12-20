# BẢNG PHÂN CÔNG & THỐNG KÊ COMMIT — LAB A15 (INT4211)

**Nhóm:** Nhóm NoName &nbsp;&nbsp;|&nbsp;&nbsp; **Đề số:** 23 &nbsp;&nbsp;|&nbsp;&nbsp; **Repo:** `https://github.com/tuandatdl/INT4211-NhomNoName-De23-EcoTour`  
**Ngày chốt số liệu:** 20/12/2026 (commit `0b9dce5` — **142 commits**, **12 Pull Requests đã merge** từ 3 nhánh `backend`, `admin-android`, `client-flutter`)

---

## 1. Bảng phân công nhiệm vụ & số commit từng thành viên

| STT | Thành viên | MSSV | Vai trò | Tài khoản GitHub / Git author | Phạm vi công việc đã hoàn thành & merge vào `main` | Số commit (`--all`) | Đạt mốc ≥ 15 commit? |
| :---: | :--- | :---: | :---: | :--- | :--- | :---: | :---: |
| 1 | **Đỗ Lê Tuấn Đạt** | `231A290089` | Nhóm trưởng | `tuandatdl` | Kiến trúc hệ thống, Backend lõi (Auth JWT, ACID `FOR UPDATE` chống overbooking, Hủy hoàn tiền `BR-02`, QR điểm danh `BR-04`, phân quyền RBAC, mật khẩu mạnh, khóa sửa giá voucher đã dùng, upload ảnh `/hinh-anh`), deploy Render + Supabase, mã hóa JWT `AndroidKeyStore`, đóng gói ký Release APK (Admin `v1.6`, Client `v1.4.0`), unit/widget tests | **53** | **Đạt** |
| 2 | **Nguyễn Nhật Duy** | `231A010060` | Thành viên / Thư ký | `Duyday2k5` (48) + `Koner.` (12) | Thiết kế CSDL 15 bảng, dữ liệu mẫu tiếng Việt (17 tour, 64 suất, 200+ đơn), Backend CRUD Tour/Lịch trình/Suất/Danh mục/Khuyến mãi, toàn bộ 12 màn hình App Admin Android, kiểm thử phản biện nghiệp vụ, viết Biên bản Sprint | **60** | **Đạt** |
| 3 | **Bùi Quang Duy** | `231A290127` | Thành viên | `buiquangduy05-gif` | App Client Flutter: Chọn suất khởi hành, Form đặt chỗ & hành khách, Dịch vụ kèm, Áp mã khuyến mãi từ CSDL, Vé điện tử QR, Lịch sử đơn 5 trạng thái & Hủy đặt chỗ, bảng 25 ca kiểm thử E2E | **19** | **Đạt** |
| 4 | **Phan Thị Anh Thư** | `221A010146` | Thành viên | `AThuw293` | App Client Flutter: Đăng nhập, Đăng ký, Đổi mật khẩu, Khám phá & lọc Tour đa tiêu chí, Chi tiết Tour & Lịch trình theo giờ, Đánh giá Tour & HDV sau hoàn tất | **10** | **Đang bổ sung (còn thiếu 5)** |
| | **Tổng cộng** | | **4 thành viên** | | **12 PR đã merge** (`#1`–`#12`) | **142** | **3/4 đạt** |

---

## 2. Kết quả lệnh Git kiểm chứng (tính đến `0b9dce5`)

### Lệnh `git shortlog -sn --all`
```text
    53  tuandatdl
    48  Duyday2k5
    19  buiquangduy05-gif
    12  Koner.
    10  AThuw293
```
*(Ghi chú: `Duyday2k5` và `Koner.` là 2 cấu hình `git config user.name` trên hai máy của cùng thành viên Nguyễn Nhật Duy → tổng 60 commits.)*

### Danh sách Pull Request đã merge vào `main` (12 PR — vượt yêu cầu ≥ 2 nhánh đã merge)
- **Nhánh `backend` → `main`:** PR `#2`, `#4`, `#7`, `#10`
- **Nhánh `admin-android` → `main`:** PR `#1`, `#6`, `#8`, `#11`
- **Nhánh `client-flutter` → `main`:** PR `#3`, `#5`, `#9`, `#12`

### Xử lý xung đột Git thực tế của nhóm
1. **Xung đột hợp nhất `client-flutter`:** Phan Thị Anh Thư và Bùi Quang Duy cùng sửa `client-flutter/pubspec.yaml` và `lib/services/api_service.dart` → nhóm trưởng giữ nguyên toàn bộ thư viện của cả hai (`http`, `shared_preferences`, `qr_flutter`, `intl`) và hợp nhất toàn bộ hàm API vào 1 lớp dùng chung, chạy `flutter analyze` (0 lỗi) và `flutter test` (24/24 pass) trước khi merge vào `main`.
2. **Xung đột merge song song trên `main` (`0a8f2ab`):** Khi `tuandatdl` push bản `v1.5` cùng lúc `Duyday2k5` vừa cập nhật `docs/BienBanSprint.md` (`ed51a7f`), nhóm dùng `git fetch` + `git merge origin/main` (tuyệt đối không `force push`) để bảo toàn 100% lịch sử commit của cả 4 thành viên.
3. **Tuân thủ `.gitignore` chuẩn Lab A15:** Không có tệp bí mật nào (`*.jks`, `keystore.properties`, `key.properties`, `.env`, `google-services.json`) bị commit; đã gỡ `admin-android/local.properties` và `admin-android/.idea/` khỏi lịch sử theo dõi Git.
