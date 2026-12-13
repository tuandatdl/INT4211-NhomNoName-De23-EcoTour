# BIÊN BẢN SPRINT REVIEW — ĐỒ ÁN INT4211

**Nhóm:** Nhóm NoName &nbsp;&nbsp;|&nbsp;&nbsp; **Mã đề:** Đề 23 &nbsp;&nbsp;|&nbsp;&nbsp; **Tên hệ thống:** Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu (EcoTour)  
**Sprint số:** 03 (Tích hợp, Kiểm thử & Đóng gói Release) &nbsp;&nbsp;|&nbsp;&nbsp; **Từ ngày:** 01/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Đến ngày:** 13/12/2026  
**Thời gian họp:** 20h00 ngày 13/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Hình thức:** Online  
**Có mặt:** Đỗ Lê Tuấn Đạt, Nguyễn Nhật Duy, Phan Thị Anh Thư, Bùi Quang Duy &nbsp;&nbsp;|&nbsp;&nbsp; **Vắng:** Không

---

## 1. Cam kết đầu sprint và kết quả

| # | Việc đã cam kết | Người làm | Trạng thái | Bằng chứng (commit / PR / kiểm chứng) |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Hoàn thiện Backend (ACID `FOR UPDATE`, hủy hoàn tiền `BR-02`, QR điểm danh `BR-04`, phân quyền 3 vai trò `BR-03`, báo cáo biểu đồ) & deploy Render + Supabase | Đỗ Lê Tuấn Đạt (`231A290089`) | **Xong** | PR `#7`, `#10`; commit `da80302`, `835009e`; live `200 OK` tại Render |
| 2 | Thiết kế CSDL 13 bảng, dữ liệu mẫu tiếng Việt có dấu (200+ bản ghi) và 5 màn hình CRUD Admin (Tour, Lịch trình, Suất, HDV, Danh mục/Khuyến mãi) | Nguyễn Nhật Duy (`231A010060`) | **Xong** | PR `#6`, `#8`, `#11`; commit `ed182e7`; chạy thực tế trên APK Release |
| 3 | Trải nghiệm App Client: Đăng nhập/Đăng ký, Khám phá & Lọc Tour đa chiều, Chi tiết Tour & Lịch trình theo giờ, Đánh giá Tour & HDV | Phan Thị Anh Thư (`221A010146`) | **Xong** | PR `#5`, `#9`, `#12`; đã hợp nhất vào `main` và chạy trên máy nhóm trưởng |
| 4 | Luồng Đặt chỗ Khách hàng: Chọn suất khởi hành, Khai báo hành khách & Dịch vụ kèm, Mã khuyến mãi, Vé QR, Lịch sử & Hủy đơn, Kiểm thử E2E | Bùi Quang Duy (`231A290127`) | **Xong** | PR `#5`, `#9`, `#12`; `flutter test` pass 100%, kiểm thử 25 ca E2E |
| 5 | Đóng gói 2 tệp APK Release đã ký `.jks` riêng, bật R8, bổ sung JUnit test (`admin-android`) và xử lý mất mạng/kéo làm mới (`client-flutter`) | Đỗ Lê Tuấn Đạt & cả nhóm | **Xong** | `EcoTour-Admin-NhomNoName.apk` (`v1.1`, `versionCode=2`) & `EcoTour-Client-NhomNoName.apk` (`v1.1.0+2`), cài test trực tiếp trên máy ảo `Pixel_8` |

> Quy ước: "Xong" chỉ được ghi khi mã đã **merge vào nhánh `main`** và chạy được trên máy của ít nhất một thành viên khác.

---

## 2. Demo đã trình bày

| Thứ tự | Tính năng | Chạy trên | Ai bấm | Kết quả |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Đăng nhập Admin (`QUAN_TRI`), tạo/chỉnh sửa Tour & Suất khởi hành, quản lý Danh mục & Khuyến mãi | App Admin (Android Release APK) | Nguyễn Nhật Duy | **Đạt** |
| 2 | Đăng nhập Client (`KHACH`), tìm/lọc tour, xem lịch trình & suất vừa tạo từ Admin, đặt chỗ áp mã `ECOTOUR10` nhận Vé QR | App Client (Flutter Release APK) | Phan Thị Anh Thư & Bùi Quang Duy | **Đạt** |
| 3 | Quét/nhập mã QR điểm danh lần 1 thành công, quét trùng lần 2 bị chặn `409`; Client làm mới thấy đổi sang Đã điểm danh & gửi đánh giá | Song song Admin + Client | Đỗ Lê Tuấn Đạt | **Đạt** |
| 4 | Đặt đơn mới → Hủy đơn trước 72h → hoàn 100% và cộng trả đúng số ghế trống; bật chế độ máy bay kiểm tra giữ danh sách cũ + `SnackBar` | App Client + Backend Render | Bùi Quang Duy | **Đạt** |

**Backend đang chạy tại:** `https://ecotour-nhomnoname-api.onrender.com`  
**Lần gọi API thành công gần nhất lúc:** 21h30 ngày 13/12/2026 (`GET /`, `/health`, `/tour`, `/tour/1/suat` → `HTTP 200 OK`)

---

## 3. Số liệu sprint

| Chỉ số | Giá trị |
| :--- | :--- |
| Tổng số commit tích lũy trên repo (`git shortlog -sn --all`) | **132+ commits** (trước đợt chốt Lab A14/F8/A15) |
| Số commit của từng người | Nguyễn Nhật Duy (`Duyday2k5` + `Koner.`): **59** / Đỗ Lê Tuấn Đạt (`tuandatdl`): **44+** / Bùi Quang Duy (`buiquangduy05-gif`): **19** / Phan Thị Anh Thư (`AThuw293`): **10** *(đang bổ sung ≥ 5 commit)* |
| Số Pull Request đã merge vào `main` | **10+ PR** (`#3` → `#12` từ 3 nhánh `backend`, `admin-android`, `client-flutter`) |
| Số màn hình đã xong / tổng số dự kiến | Admin Android: **11 / 11** · Client Flutter: **10 / 10** |
| Số endpoint API đã xong / tổng số dự kiến | **35+ / 35+ endpoints** (Auth, Tour, Lịch trình, Suất, Đặt chỗ, Điểm danh QR, Đánh giá, Khuyến mãi, Danh mục, Báo cáo) |
| Kết quả kiểm thử tự động | Backend `node --test`: pass · Admin Android JUnit: **26/26** pass · Client Flutter: **24+/24+** pass (`0` issues) |

---

## 4. Việc chưa xong và lý do

| Việc | Lý do thật (không viết "không đủ thời gian") | Hướng xử lý | Hạn mới |
| :--- | :--- | :--- | :---: |
| Số commit cá nhân của Phan Thị Anh Thư mới đạt 10/15 | Bạn làm nhiều thay đổi trong 1 lần commit lớn và một phần thao tác nhầm nhánh `main` trước khi dọn | Anh Thư mở PR từ nhánh `client-flutter` bổ sung ảnh chụp dự phòng, rà soát bảng ca kiểm thử và hoàn thiện slide phần mình (≥ 5 commit thật) | 15/12/2026 |
| Chụp bộ ảnh dự phòng cho toàn bộ 7 bước demo | Nhóm vừa chốt xong giao diện icon mới và bản APK Release v1.1 ký `.jks` | Cả nhóm chụp lại bộ ảnh chuẩn trên máy thật sau buổi chạy thử đầu tiên | 15/12/2026 |

---

## 5. Vướng mắc cần giảng viên hoặc nhóm khác hỗ trợ

1. Không có vướng mắc chặn kỹ thuật; hệ thống 3 tầng (Backend Render + Supabase + 2 APK Release) đã thông suốt.
2. Lưu ý hạ tầng: Render gói Free ngủ sau 15 phút không có request → nhóm sẽ gọi đánh thức `GET /health` trước buổi bảo vệ 5 phút.

---

## 6. Cam kết cho giai đoạn chốt trước bảo vệ

| # | Việc | Người làm | Hạn | Tiêu chí coi là xong |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Bổ sung ≥ 5 commit thật qua PR (ảnh demo, rà soát tài liệu/UI) | Phan Thị Anh Thư | 15/12/2026 | `git shortlog -sn --all` ghi nhận `AThuw293` ≥ 15 commits đã merge vào `main` |
| 2 | Bật Branch Protection trên GitHub cho nhánh `main` | Đỗ Lê Tuấn Đạt | 14/12/2026 | Chụp ảnh cài đặt `Require a pull request before merging` trên GitHub |
| 3 | Chạy thử trọn vẹn kịch bản demo 12 phút tối thiểu 2 lượt bấm giờ | Cả 4 thành viên | Trước bảo vệ 3 ngày | Tổng thời lượng 11–12 phút, không crash, chuyển mượt Admin → Client |
| 4 | Cài sẵn 2 tệp APK Release `v1.1` (`versionCode=2`) lên 2 thiết bị demo + chụp ảnh dự phòng | Nguyễn Nhật Duy & Bùi Quang Duy | Trước bảo vệ 1 ngày | Cả 2 máy mở trực tiếp bản Release, phát 4G dự phòng đã test gọi API thành công |

---

## 7. Rút kinh nghiệm (mỗi người một câu)

| Thành viên | Việc nên tiếp tục làm | Việc nên dừng lại |
| :--- | :--- | :--- |
| **Đỗ Lê Tuấn Đạt** | Luôn chạy test E2E và cài thử APK Release trên máy ảo trước khi bàn giao | Không chỉnh sửa sát giờ mà quên chạy lại test chéo cả 3 phân hệ |
| **Nguyễn Nhật Duy** | Kiểm tra kỹ luồng nghiệp vụ và phân quyền giữa `QUAN_TRI` và `DIEU_HANH` | Không đặt tên trường JSON khác chuẩn Backend gây lệch parse trên Android |
| **Phan Thị Anh Thư** | Chia nhỏ commit theo từng màn hình và tạo PR trên nhánh `client-flutter` | Không upload trực tiếp tệp từ máy lên nhánh `main` |
| **Bùi Quang Duy** | Ghi log rõ ràng các ca kiểm thử biên và đối chiếu công thức tính tiền với Backend | Không bỏ qua kiểm tra mất mạng lúc kéo làm mới danh sách |

---

**Thư ký:** Phan Thị Anh Thư &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; **Nhóm trưởng ký:** Đỗ Lê Tuấn Đạt  
*Tài liệu đặt tại `docs/BienBanSprint.md` theo chuẩn Lab A15 — INT4211.*
