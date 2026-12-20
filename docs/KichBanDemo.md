# KỊCH BẢN DEMO — BẢO VỆ ĐỒ ÁN INT4211 (12 phút)

**Nhóm:** Nhóm NoName &nbsp;&nbsp;|&nbsp;&nbsp; **Đề số:** 23 &nbsp;&nbsp;|&nbsp;&nbsp; **Tên hệ thống:** Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu (EcoTour)

> **Lưu ý:** Cả 4 thành viên tập chạy trọn vẹn kịch bản này **ít nhất 2 lần bấm giờ** trước buổi bảo vệ. Mọi tính năng trình diễn đều chạy trên **APK Release đã ký** (không chạy qua Android Studio).

---

## 1. Chuẩn bị trước khi vào phòng (9 việc bắt buộc)

| # | Việc cần kiểm tra | Ai phụ trách | Xong? |
| :---: | :--- | :--- | :---: |
| 1 | Đánh thức Backend Render trước giờ bảo vệ **5 phút** (`GET https://ecotour-nhomnoname-api.onrender.com/health` trả `200 OK`) | Đỗ Lê Tuấn Đạt | [x] |
| 2 | Đăng nhập Supabase Dashboard kiểm tra project chưa bị Pause (ngủ sau 7 ngày không hoạt động) | Nguyễn Nhật Duy | [x] |
| 3 | Xác nhận CSDL có đầy đủ **15 bảng** (13 bảng nghiệp vụ cốt lõi + `khuyen_mai` + `hinh_anh`), **17 tour**, **200+ đơn**, dữ liệu mẫu tiếng Việt có dấu đầy đủ | Nguyễn Nhật Duy | [x] |
| 4 | Chuẩn bị **2 thiết bị**: Máy 1 cài `EcoTour-Admin-NhomNoName.apk` (`v1.6`, `versionCode=7`), Máy 2 cài `EcoTour-Client-NhomNoName.apk` (`v1.4.0`, `versionCode=5`) *(gỡ bản debug cũ trước khi cài)* | Cả nhóm | [ ] |
| 5 | Xác nhận cả 2 app đều là bản **Release đã ký** (chứng chỉ V2 riêng), icon riêng, không chạy từ chế độ Debug | Đỗ Lê Tuấn Đạt | [x] |
| 6 | Ghi sẵn tài khoản demo chuẩn để nhập nhanh:<br>• Quản trị: `admin@ecotour.vn` / `123456`<br>• Điều hành: `dieuhanh@ecotour.vn` / `123456`<br>• Khách: `khach2@gmail.com` / `123456` | Bùi Quang Duy | [x] |
| 7 | Chuẩn bị mạng **4G phát từ điện thoại** dự phòng, đã test gọi API thành công trước giờ vào phòng | Phan Thị Anh Thư | [ ] |
| 8 | Mở sẵn Slide, GitHub, Supabase & bộ ảnh chụp dự phòng tại `~/Downloads/EcoTour-Demo-DuPhong/` (**19 ảnh** đủ mọi bước demo + Chế độ máy bay) | Đỗ Lê Tuấn Đạt | [x] |
| 9 | Bật **Do Not Disturb (Không làm phiền)** trên máy chiếu và cả 2 điện thoại demo | Cả nhóm | [ ] |

### Nhật ký chạy thử bấm giờ trên bản Release (`Pixel_8`, đã nâng cấp tới Admin `v1.6` / Client `v1.4.0`)
- **Lượt 1 (Full E2E + Chụp ảnh dự phòng):** Khởi động Backend Render (`0.11s`–`0.72s`, HTTP `200 OK`) → duyệt 7 màn hình Admin → đặt tour áp `ECOTOUR10` trên Client (`550.000đ → 495.000đ`, sinh QR `VE-CGVT-62EE61F5`) → điểm danh QR bên Admin (`201 OK` lần 1, chặn trùng `409` lần 2) → làm mới vé Client → bật Chế độ máy bay kiểm tra giữ danh sách + `SnackBar` đỏ. Tất cả **19 ảnh dự phòng** lưu tại `~/Downloads/EcoTour-Demo-DuPhong/`.
- **Lượt 2 (Chạy rà tốc độ thao tác & Logcat + kiểm thử bản `v1.6`):** Backend `/health` (`0.19s`), `/tour` (`0.59s`), `/hinh-anh` live; Admin `v1.6` (ảnh tour + upload ảnh + khóa giá voucher đã dùng + đổi mật khẩu) & Client `v1.4.0` (5 trạng thái + đánh giá sau `HOAN_TAT` + rule mật khẩu mạnh) đạt **0 crash/FATAL** trong Logcat. Thời gian thao tác kỹ thuật thực tế ~1–2 phút, dư thời gian thoải mái cho 4 thành viên thuyết trình trong khung **12 phút**.

---

## 2. Dàn bài chi tiết 12 phút (Demo trực tiếp chiếm 7 phút)

| Phút | Nội dung trình bày | Người nói | Màn hình chiếu |
| :---: | :--- | :--- | :--- |
| **0–1** | **Bài toán & Người dùng** (1 câu gọn): *"Hệ thống EcoTour số hóa trọn vẹn việc quản lý quỹ chỗ, đặt tour sinh thái Cần Giờ – Vũng Tàu theo đoàn, xuất vé QR và điểm danh tại bến cho Khách du lịch, Điều hành/HDV và Quản trị viên."* | Đỗ Lê Tuấn Đạt | Slide 1–2 |
| **1–2** | **Kiến trúc tổng thể**: 2 app di động (Android Java + Flutter) ↔ Backend Node.js/Express trên Render ↔ PostgreSQL trên Supabase (15 bảng). | Đỗ Lê Tuấn Đạt | Slide kiến trúc (1 hình) |
| **2–6** | **Demo App Admin (`v1.6` — 4 phút)**:<br>1. Đăng nhập nhanh `dieuhanh@ecotour.vn` (`DIEU_HANH`) rồi chuyển sang `admin@ecotour.vn` (`QUAN_TRI`) để chứng minh phân quyền UI + Backend.<br>2. Mở **Quản lý Tour** → chỉ danh sách tour có ảnh đại diện, mở Sửa tour cho thấy nút **Chọn ảnh từ máy** (upload ảnh lưu bền trên Supabase) và chỉnh 1 thông tin có dấu tiếng Việt → Lưu.<br>3. Mở **Khuyến mãi** → bấm Sửa `ECOTOUR10` chứng minh **khóa sửa giá** với voucher đã có lượt dùng.<br>4. Lướt nhanh **Đơn đặt chỗ** (5 trạng thái), **Biểu đồ tỷ lệ lấp đầy & doanh thu**, và nút **Đổi mật khẩu**. | Nguyễn Nhật Duy | Máy 1 (App Admin Release `v1.6`) |
| **6–9** | **Demo App Client (`v1.4.0`) nối liền mạch từ Admin (3 phút)**:<br>1. Mở app Client → kéo làm mới thấy **đúng thay đổi vừa lưu bên Admin**.<br>2. Dùng bộ lọc Cần Giờ / Vũng Tàu + xem **Lịch trình chi tiết theo giờ**.<br>3. Đăng nhập `khach2@gmail.com` → Chọn suất → Nhập hành khách + dịch vụ kèm + áp mã `ECOTOUR10` → Đặt chỗ thành công ra **Vé điện tử QR**.<br>4. Chuyển nhanh sang Máy 1 (**Quét/nhập QR điểm danh**): quét lần 1 thành công (`DA_CHECKIN`), quét lần 2 bị chặn báo trùng `409` → đổi đúng suất khởi hành sang **`HOAN_TAT`** → Máy 2 làm mới vé thấy chuyển sang tab **Hoàn tất** và mở nút gửi **Đánh giá sao**.<br>5. Thao tác **Hủy đơn** một đơn khác chưa khởi hành → tự tính hoàn tiền 100% và cộng trả ghế trống. | Phan Thị Anh Thư (khám phá & đánh giá) + Bùi Quang Duy (đặt chỗ, QR & hủy vé) | Máy 2 (App Client Release `v1.4.0`) + Máy 1 |
| **9–10** | **Điểm nhấn kỹ thuật Đề 23**: Trình bày khóa dòng `SELECT ... FOR UPDATE OF s` trong transaction ACID chống bán vượt ghế (Overbooking — `BR-01`) và công thức hoàn tiền tự động theo múi giờ `Asia/Ho_Chi_Minh` (`BR-02`). | Đỗ Lê Tuấn Đạt | Mở nhanh `backend/src/routes/datCho.routes.js` |
| **10–11** | **Phân công & Đóng góp thực tế**: Chiếu bảng phân công 4 thành viên + kết quả `git shortlog -sn --all` và lịch sử 12 PR đã merge. | Phan Thị Anh Thư | GitHub `Insights → Contributors` |
| **11–12** | **Hạn chế còn lại & Hướng phát triển** (nói thật): Chưa tích hợp cổng thanh toán trực tuyến thật (VNPay/MoMo), Render gói Free có độ trễ đánh thức 30–60s khi nhàn rỗi; hướng mở rộng: lưu cache SQLite ngoại tuyến, thông báo đẩy nhắc giờ tập trung. | Bùi Quang Duy | Slide cuối |

---

## 3. Năm quy tắc demo bắt buộc

1. **Đi một mạch từ Admin sang Client:** Bắt buộc tạo/sửa dữ liệu trên App Admin rồi mở ngay App Client cho thấy dữ liệu xuất hiện — chứng minh 2 app dùng chung 1 Backend thật.
2. **Không demo tính năng chưa chạy thử trước đó:** Chỉ bấm đúng kịch bản đã luyện mượt; không đổi thật mật khẩu tài khoản seed `123456` trong lúc demo (chỉ thử nhập mật khẩu yếu để chứng minh rule mật khẩu mạnh rồi bấm Hủy).
3. **Sẵn ảnh chụp dự phòng cho mọi bước:** Nếu Wi-Fi & 4G đều gặp sự cố, nói thẳng với hội đồng *"em xin chuyển sang ảnh chụp dự phòng vì mạng phòng học mất kết nối"* và tiếp tục trình bày, không đứng im sửa code.
4. **Không đọc mã nguồn trên máy chiếu:** Chỉ mở đúng tệp khi hội đồng hỏi.
5. **Cả 4 thành viên đều nói ít nhất 1 lượt** để đảm bảo chấm điểm cá nhân.

---

## 4. Câu hỏi hội đồng hay hỏi — Chỉ rõ nơi mở ra chứng minh

| Câu hỏi của hội đồng | Mở tệp / màn hình nào để chứng minh ngay |
| :--- | :--- |
| **Mật khẩu & JWT Token lưu thế nào?** | Mật khẩu đăng ký/đổi mới/tạo HDV kiểm tra đủ mạnh ở cả 3 tầng (`v1.4`+) và băm bằng **bcrypt** ở backend (mở bảng `nguoi_dung` trên Supabase). JWT Token trên cả 2 app đều được mã hóa **AES-256-GCM bằng AndroidKeyStore** (không lưu bản rõ): mở `admin-android/.../TokenStore.java` và `client-flutter/.../MainActivity.kt` + `secure_token_storage.dart`. |
| **Gõ dấu nháy đơn `'` vào ô tìm kiếm thì sao?** | Gõ trực tiếp `'` vào ô tìm kiếm Tour (app không lỗi, trả kết quả bình thường) và mở `backend/src/routes/tour.routes.js` chỉ truy vấn tham số hóa `$1, $2` (tuyệt đối không nối chuỗi SQL). |
| **Ai được gọi API xóa / quản trị?** | Mở `backend/src/middleware/auth.js` (`xacThuc`, `choPhep('QUAN_TRI')`) và `backend/src/routes/tour.routes.js` — chứng minh phân quyền chặn cứng ở **Backend** (`403 Forbidden`), không chỉ ẩn nút trên UI. |
| **Làm sao chống bán vượt số chỗ khi nhiều người đặt cùng lúc?** | Mở `backend/src/routes/datCho.routes.js` chỉ khối `BEGIN` → `SELECT ... FROM suat_khoi_hanh WHERE id = $1 FOR UPDATE OF s` → kiểm tra `so_cho_con_lai` → `COMMIT` / `ROLLBACK` (`409 Conflict`). |
| **Vì sao tách Quản trị & Điều hành? Vì sao khóa sửa giá voucher đã dùng?** | Quản trị giữ quyền tài chính/nhân sự/giá vé, Điều hành tập trung vận hành & quét QR tại bến; voucher đã có lượt dùng khóa sửa giá ở `PUT /khuyen-mai/:id` (`409`) và trên UI để bảo toàn đối soát đơn cũ. |
| **Dữ liệu tiếng Việt có dấu hiển thị thế nào?** | Demo trực tiếp bản ghi có dấu ("Rừng Sác Cần Giờ – Đảo Khỉ") và chỉ `utf8.decode(res.bodyBytes)` tại `client-flutter/lib/services/api_service.dart`. |
| **App mất mạng thì sao?** | Bật **Chế độ máy bay** trực tiếp trên máy demo: kéo làm mới danh sách tour → danh sách cũ vẫn giữ nguyên kèm `SnackBar` tiếng Việt *"Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc 4G."* và nút **Thử lại**. |
| **Người nào làm phần nào? Xung đột Git xử lý ra sao?** | Mở tab **Insights → Contributors** / `git shortlog -sn --all` và kể lại quá trình xử lý xung đột gộp nhánh `client-flutter` (khôi phục `pubspec.yaml` & `api_service.dart` chung giữa Anh Thư và Quang Duy mà không mất code của ai). |

---

## 5. Chấm thử trong nhóm trước buổi bảo vệ

- **Người đóng vai hội đồng:** Nguyễn Nhật Duy chấm phần Backend + Client Flutter; Đỗ Lê Tuấn Đạt chấm phần Admin Android + CSDL.
- **Kết quả rà soát nội bộ (20/12/2026):** Đã bắt và vá dứt điểm toàn bộ lỗi nghiệp vụ phát hiện khi chấm chéo — tiến trình 5 trạng thái (`HOAN_TAT`), chỉ đánh giá sau khi hoàn tất, dọn sạch 68 đánh giá cũ lệch trạng thái trên Supabase, rule mật khẩu mạnh 3 tầng, khóa sửa giá voucher đã dùng, Đổi mật khẩu Admin và hiển thị/upload ảnh tour.
