# BIÊN BẢN SPRINT REVIEW — ĐỒ ÁN INT4211

**Nhóm:** Nhóm NoName &nbsp;&nbsp;|&nbsp;&nbsp; **Mã đề:** Đề 23 &nbsp;&nbsp;|&nbsp;&nbsp; **Tên hệ thống:** Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu (EcoTour)  
**Sprint số:** 03 (Tích hợp, Bảo mật, Kiểm thử & Đóng gói Release Admin `v1.6` / Client `v1.4.0`) &nbsp;&nbsp;|&nbsp;&nbsp; **Từ ngày:** 01/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Đến ngày:** 20/12/2026  
**Thời gian họp:** 13h30 ngày 20/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Hình thức:** Online  
**Có mặt:** Đỗ Lê Tuấn Đạt, Nguyễn Nhật Duy, Phan Thị Anh Thư, Bùi Quang Duy &nbsp;&nbsp;|&nbsp;&nbsp; **Vắng:** Không

---

## 1. Cam kết đầu sprint và kết quả

| # | Việc đã cam kết | Người làm | Trạng thái | Bằng chứng (commit / PR / kiểm chứng) |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Hoàn thiện Backend (ACID `FOR UPDATE`, hủy hoàn tiền `BR-02`, QR điểm danh `BR-04`, phân quyền chặt `QUAN_TRI`/`DIEU_HANH` `BR-03`, quy tắc mật khẩu mạnh, khóa sửa giá voucher đã dùng, upload ảnh bền `/hinh-anh/upload`) & deploy Render + Supabase | Đỗ Lê Tuấn Đạt (`231A290089`) | **Xong** | PR `#7`, `#10`; commit `835009e`, `9aa3de7`, `25b3b0a`, `bdeb869`, `0b9dce5`; live `200 OK` tại Render |
| 2 | Thiết kế CSDL **15 bảng** (13 bảng nghiệp vụ cốt lõi + `khuyen_mai` + `hinh_anh`), dữ liệu mẫu tiếng Việt có dấu (200+ đơn) và **12 màn hình** Admin CRUD (Tour có ảnh & upload file, Lịch trình, Suất, HDV, Điểm đến/Dịch vụ kèm, Khuyến mãi khóa giá khi đã dùng, Đặt chỗ 5 trạng thái, Quét QR, Biểu đồ, Đổi mật khẩu) | Nguyễn Nhật Duy (`231A010060`) | **Xong** | PR `#6`, `#8`, `#11`; commit `ed182e7`, `60db851`, `ed51a7f`; chạy thực tế trên APK Release `v1.6` |
| 3 | Trải nghiệm App Client (**12 màn hình** + hộp thoại đăng nhập): Đăng nhập/Đăng ký/Đổi mật khẩu mạnh, Khám phá & Lọc Tour đa chiều, Chi tiết Tour & Lịch trình theo giờ, Đánh giá Tour & HDV (chỉ mở khi đơn/suất `HOAN_TAT`) | Phan Thị Anh Thư (`221A010146`) | **Xong** | PR `#5`, `#9`, `#12`; đã hợp nhất vào `main` và kiểm thử giao diện `360dp` |
| 4 | Luồng Đặt chỗ Khách hàng: Chọn suất khởi hành, Khai báo hành khách & Dịch vụ kèm, Mã khuyến mãi từ CSDL, Vé QR, Lịch sử 5 trạng thái (`Tất cả`, `Đã đặt`, `Đã lên xe`, `Hoàn tất`, `Đã hủy`) & Hủy đơn | Bùi Quang Duy (`231A290127`) | **Xong** | PR `#5`, `#9`, `#12`; `flutter test` pass **24/24**, kiểm thử 25 ca E2E |
| 5 | Đóng gói 2 tệp APK Release đã ký `.jks` riêng (Admin `v1.6` `versionCode=7`, Client `v1.4.0` `versionCode=5`), bật R8 & ProGuard, mã hóa JWT bằng `AndroidKeyStore` AES-256-GCM, JUnit test (`admin-android` **26/26**), gỡ `local.properties`/`.idea/` khỏi Git | Đỗ Lê Tuấn Đạt & cả nhóm | **Xong** | Commit `189ff16`, `77d3926`, `25b3b0a`, `0b9dce5`; `19 ảnh` dự phòng & cài thật chạy mượt trên `Pixel_8` |

> Quy ước: "Xong" chỉ được ghi khi mã đã **merge vào nhánh `main`** và chạy được trên máy của ít nhất một thành viên khác.

---

## 2. Demo đã trình bày & kiểm chứng thực tế

| Thứ tự | Tính năng | Chạy trên | Ai bấm | Kết quả |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Đăng nhập Admin (`QUAN_TRI` vs `DIEU_HANH` kiểm chứng phân quyền), xem ảnh tour trong danh sách, upload file ảnh & sửa Tour, kiểm tra khóa sửa giá mã `ECOTOUR10` đã dùng, Đổi mật khẩu, xem Biểu đồ | App Admin Release `v1.6` (`versionCode=7`) | Nguyễn Nhật Duy | **Đạt** |
| 2 | Đăng nhập Client (`KHACH`), tìm/lọc tour, xem lịch trình & suất đồng bộ từ Admin, đặt chỗ áp mã `ECOTOUR10` nhận Vé QR (`VE-CGVT-...`) | App Client Release `v1.4.0` (`versionCode=5`) | Phan Thị Anh Thư & Bùi Quang Duy | **Đạt** |
| 3 | Quét/nhập mã QR điểm danh lần 1 thành công (`DA_CHECKIN`), quét trùng lần 2 bị chặn `409`; khi chưa hoàn tất nút Đánh giá bị khóa → Admin đổi đúng suất sang `HOAN_TAT` → Client tự chuyển sang tab **Hoàn tất** và gửi **Đánh giá sao** thành công | Song song Admin + Client | Đỗ Lê Tuấn Đạt | **Đạt** |
| 4 | Hủy đơn chưa lên xe trước 72h → hoàn 100%, cộng trả ghế trống và hoàn lượt mã khuyến mãi; bật chế độ máy bay kiểm tra giữ danh sách cũ + `SnackBar` | App Client + Backend Render | Bùi Quang Duy | **Đạt** |

**Backend đang chạy tại:** `https://ecotour-nhomnoname-api.onrender.com`  
**Lần gọi API thành công gần nhất lúc:** 14h12 ngày 20/12/2026 (`GET /health` → `HTTP 200 OK`, `GET /hinh-anh/999999` → `HTTP 404` xác nhận bản `v1.6` `0b9dce5` đã live)

---

## 3. Số liệu sprint

| Chỉ số | Giá trị |
| :--- | :--- |
| Tổng số commit tích lũy trên repo (`git rev-list --count --all`, tính đến `0b9dce5`) | **142 commits** (**142** commits trên `main`, đồng bộ 4 nhánh) |
| Số commit của từng người (`git shortlog -sn --all`) | Nguyễn Nhật Duy (`Duyday2k5`: 48 + `Koner.`: 12): **60** · Đỗ Lê Tuấn Đạt (`tuandatdl`): **53** · Bùi Quang Duy (`buiquangduy05-gif`): **19** · Phan Thị Anh Thư (`AThuw293`): **10** *(đang bổ sung ≥ 5 commit)* |
| Số Pull Request đã merge vào `main` | **12 PR** (`#1` → `#12` từ 3 nhánh `backend`, `admin-android`, `client-flutter`) |
| Số issue đang mở | **0** |
| Số màn hình đã xong / tổng số dự kiến | Admin Android: **12 / 12 Activity** · Client Flutter: **12 / 12 màn hình** (+ 1 hộp thoại đăng nhập tạm) |
| Số endpoint API đã xong / tổng số dự kiến | **59 / 59 endpoints** (Auth, Tour, Lịch trình, Suất, Đặt chỗ, Điểm danh QR, Đánh giá, Khuyến mãi, Danh mục, Báo cáo, Upload/Đọc Hình ảnh) |
| Kết quả kiểm thử tự động | Backend `node --test`: **7/7** pass · Admin Android JUnit: **26/26** pass (`0` lint error) · Client Flutter: **24/24** pass (`0` issues, `0` overflow 360dp) |

---

## 4. Việc chưa xong và lý do

| Việc | Lý do thật (không viết "không đủ thời gian") | Hướng xử lý | Hạn mới |
| :--- | :--- | :--- | :---: |
| Số commit cá nhân của Phan Thị Anh Thư mới đạt 10/15 | Bạn gộp nhiều thay đổi trong 1 lần commit lớn và một phần thao tác nhầm nhánh `main` trước khi dọn | Anh Thư mở PR từ nhánh `client-flutter` bổ sung tài liệu test, ảnh chụp kiểm thử bản mới và hoàn thiện slide phần mình (≥ 5 commit thật) | Trước bảo vệ (22/12/2026) |
| Cài đặt bản Release mới nhất (Admin `v1.6`, Client `v1.4.0`) lên đủ 2 máy thật demo | Hiện đã cài và chạy mượt trên máy ảo `Pixel_8`, cần cài sẵn lên 2 điện thoại thật mang vào phòng bảo vệ | Gửi 2 tệp APK mới trong `~/Downloads` để Duy & Quang Duy cài đè lên 2 máy thật + test 4G dự phòng | Trước bảo vệ 1 ngày |

---

## 5. Vướng mắc cần giảng viên hoặc nhóm khác hỗ trợ

1. Không có vướng mắc chặn kỹ thuật; hệ thống 3 tầng (Backend Render + Supabase 15 bảng + 2 APK Release) đã chạy thông suốt.
2. Lưu ý hạ tầng: Render gói Free ngủ sau 15 phút nhàn rỗi → nhóm sẽ gọi đánh thức `GET /health` trước buổi bảo vệ 5 phút và chuẩn bị sẵn 19 ảnh chụp dự phòng.

---

## 6. Cam kết cho giai đoạn chốt trước bảo vệ

| # | Việc | Người làm | Hạn | Tiêu chí coi là xong |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Bổ sung ≥ 5 commit thật qua PR (rà soát tài liệu, bảng test, slide bảo vệ) | Phan Thị Anh Thư | Trước bảo vệ 1 ngày | `git shortlog -sn --all` ghi nhận `AThuw293` ≥ 15 commits đã merge vào `main` |
| 2 | Bật Branch Protection trên GitHub cho nhánh `main` | Đỗ Lê Tuấn Đạt | Cuối buổi hôm nay | Bật `Require a pull request before merging` + `Require approvals: 1` trên GitHub Settings → Branches |
| 3 | Tổng duyệt thuyết trình nhóm 12 phút (bấm giờ 2 lượt) | Cả 4 thành viên | Trước bảo vệ 1 ngày | Tổng thời lượng 11–12 phút, không crash, đi 1 mạch Admin → Client |
| 4 | Cài sẵn 2 tệp APK Release (Admin `v1.6`, Client `v1.4.0`) lên 2 thiết bị thật + test 4G | Nguyễn Nhật Duy & Bùi Quang Duy | Trước bảo vệ 1 ngày | Cả 2 máy mở bản Release gọi API qua 4G ổn định & có sẵn 19 ảnh dự phòng |

---

## 7. Rút kinh nghiệm (mỗi người một câu)

| Thành viên | Việc nên tiếp tục làm | Việc nên dừng lại |
| :--- | :--- | :--- |
| **Đỗ Lê Tuấn Đạt** | Luôn chạy test tự động cả 3 tầng và cài thử APK Release thật trước khi bàn giao | Không chỉnh sửa sát giờ mà quên đối chiếu lại ngày suất khởi hành khi demo |
| **Nguyễn Nhật Duy** | Soi kỹ các trường hợp biên nghiệp vụ (phân quyền, khóa sửa giá voucher đã dùng, đánh giá sau hoàn tất) | Không commit `local.properties` và thư mục `.idea/` từ máy Windows lên Git |
| **Phan Thị Anh Thư** | Chia nhỏ commit theo từng tính năng và tạo Pull Request trên nhánh `client-flutter` | Không upload trực tiếp tệp từ máy lên nhánh `main` |
| **Bùi Quang Duy** | Ghi log rõ ràng các ca kiểm thử biên và đối chiếu công thức tính tiền khớp 100% Backend | Không bỏ qua kiểm tra mất mạng (Chế độ máy bay) lúc kéo làm mới danh sách |

---

**Thư ký:** Nguyễn Nhật Duy &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; **Nhóm trưởng ký:** Đỗ Lê Tuấn Đạt  
*Tài liệu đặt tại `docs/BienBanSprint.md` theo chuẩn Lab A15 — INT4211.*
