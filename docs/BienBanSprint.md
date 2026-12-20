# BIÊN BẢN SPRINT REVIEW — ĐỒ ÁN INT4211

**Nhóm:** Nhóm NoName &nbsp;&nbsp;|&nbsp;&nbsp; **Mã đề:** Đề 23 &nbsp;&nbsp;|&nbsp;&nbsp; **Tên hệ thống:** Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu (EcoTour)  
**Sprint số:** 03 (Tích hợp, Bảo mật, Kiểm thử & Đóng gói Release `v1.4`) &nbsp;&nbsp;|&nbsp;&nbsp; **Từ ngày:** 01/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Đến ngày:** 20/12/2026  
**Thời gian họp:** 13h30 ngày 20/12/2026 &nbsp;&nbsp;|&nbsp;&nbsp; **Hình thức:** Online  
**Có mặt:** Đỗ Lê Tuấn Đạt, Nguyễn Nhật Duy, Phan Thị Anh Thư, Bùi Quang Duy &nbsp;&nbsp;|&nbsp;&nbsp; **Vắng:** Không

---

## 1. Cam kết đầu sprint và kết quả

| # | Việc đã cam kết | Người làm | Trạng thái | Bằng chứng (commit / PR / kiểm chứng) |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Hoàn thiện Backend (ACID `FOR UPDATE`, hủy hoàn tiền `BR-02`, QR điểm danh `BR-04`, phân quyền chặt `QUAN_TRI`/`DIEU_HANH` `BR-03`, quy tắc mật khẩu mạnh, báo cáo biểu đồ) & deploy Render + Supabase | Đỗ Lê Tuấn Đạt (`231A290089`) | **Xong** | PR `#7`, `#10`; commit `835009e`, `da80302`, `9aa3de7`, `25b3b0a`; live `200 OK` tại Render |
| 2 | Thiết kế CSDL **14 bảng** (13 bảng nghiệp vụ cốt lõi + bảng `khuyen_mai`), dữ liệu mẫu tiếng Việt có dấu (200+ đơn đặt chỗ) và **12 màn hình** Admin CRUD (Tour, Lịch trình, Suất, HDV, Điểm đến/Dịch vụ kèm, Khuyến mãi, Đặt chỗ, Quét QR, Biểu đồ) | Nguyễn Nhật Duy (`231A010060`) | **Xong** | PR `#6`, `#8`, `#11`; commit `ed182e7`, `60db851`; chạy thực tế trên APK Release |
| 3 | Trải nghiệm App Client (**12 màn hình** + hộp thoại đăng nhập): Đăng nhập/Đăng ký/Đổi mật khẩu mạnh, Khám phá & Lọc Tour đa chiều, Chi tiết Tour & Lịch trình theo giờ, Đánh giá Tour & HDV (chỉ mở khi đơn/suất `HOAN_TAT`) | Phan Thị Anh Thư (`221A010146`) | **Xong** | PR `#5`, `#9`, `#12`; đã hợp nhất vào `main` và chạy kiểm thử giao diện 360dp |
| 4 | Luồng Đặt chỗ Khách hàng: Chọn suất khởi hành, Khai báo hành khách & Dịch vụ kèm, Mã khuyến mãi từ CSDL, Vé QR, Lịch sử 5 trạng thái (`DA_DAT`, `DA_CHECKIN`/`KHOI_HANH`, `HOAN_TAT`, `DA_HUY`) & Hủy đơn | Bùi Quang Duy (`231A290127`) | **Xong** | PR `#5`, `#9`, `#12`; `flutter test` pass **24/24**, kiểm thử 25 ca E2E |
| 5 | Đóng gói 2 tệp APK Release `v1.4` (`versionCode = 5`) đã ký `.jks` riêng, bật R8 & ProGuard, mã hóa JWT bằng `AndroidKeyStore` AES-256-GCM, JUnit test (`admin-android` **26/26**) và xử lý mất mạng/kéo làm mới (`client-flutter`) | Đỗ Lê Tuấn Đạt & cả nhóm | **Xong** | Commit `189ff16`, `77d3926`, `25b3b0a`; `19 ảnh` dự phòng & 2 lượt chạy thử bấm giờ đạt `0 crash` trên `Pixel_8` |

> Quy ước: "Xong" chỉ được ghi khi mã đã **merge vào nhánh `main`** và chạy được trên máy của ít nhất một thành viên khác.

---

## 2. Demo đã trình bày & kiểm chứng thực tế

| Thứ tự | Tính năng | Chạy trên | Ai bấm | Kết quả |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Đăng nhập Admin (`QUAN_TRI`), tạo/chỉnh sửa Tour & Suất khởi hành, quản lý Danh mục & Khuyến mãi | App Admin (Android Release APK) | Nguyễn Nhật Duy | **Đạt** |
| 2 | Đăng nhập Client (`KHACH`), tìm/lọc tour, xem lịch trình & suất vừa tạo từ Admin, đặt chỗ áp mã `ECOTOUR10` nhận Vé QR | App Client (Flutter Release APK) | Phan Thị Anh Thư & Bùi Quang Duy | **Đạt** |
| 3 | Quét/nhập mã QR điểm danh lần 1 thành công (`DA_CHECKIN`), quét trùng lần 2 bị chặn `409`; chưa kết thúc chuyến sẽ chưa cho đánh giá → Admin chuyển suất sang `HOAN_TAT` → Client đổi trạng thái **Hoàn tất** và gửi **Đánh giá sao** thành công | Song song Admin + Client | Đỗ Lê Tuấn Đạt | **Đạt** |
| 4 | Đặt đơn mới → Hủy đơn trước 72h → hoàn 100%, cộng trả ghế trống và hoàn lượt mã khuyến mãi; bật chế độ máy bay kiểm tra giữ danh sách cũ + `SnackBar` | App Client + Backend Render | Bùi Quang Duy | **Đạt** |

**Backend đang chạy tại:** `https://ecotour-nhomnoname-api.onrender.com`  
**Cập nhật gần nhất đến phiên bản:** `v1.4` (`20/12/2026`, `GET /`, `/health`, `/tour`, `/tour/1/suat` → `HTTP 200 OK`)

---

## 3. Số liệu sprint

| Chỉ số | Giá trị |
| :--- | :--- |
| Tổng số commit tích lũy trên repo (`git rev-list --count --all`) | **140 commits** (**138** commits trên `main`) |
| Số commit của từng người (`git shortlog -sn --all`) | Nguyễn Nhật Duy (`Duyday2k5`: 49 + `Koner.`: 12): **61** / Đỗ Lê Tuấn Đạt (`tuandatdl`): **50** / Bùi Quang Duy (`buiquangduy05-gif`): **19** / Phan Thị Anh Thư (`AThuw293`): **10** *(đang bổ sung ≥ 5 commit)* |
| Số Pull Request đã merge vào `main` | **12 PR** (`#1` → `#12` từ 3 nhánh `backend`, `admin-android`, `client-flutter`) |
| Số màn hình đã xong / tổng số dự kiến | Admin Android: **12 / 12 Activity** · Client Flutter: **12 / 12 màn hình** (+ 1 hộp thoại đăng nhập tạm) |
| Số endpoint API đã xong / tổng số dự kiến | **57 endpoints** (Auth, Tour, Lịch trình, Suất, Đặt chỗ, Điểm danh QR, Đánh giá, Khuyến mãi, Danh mục, Báo cáo) |
| Kết quả kiểm thử tự động | Backend `node --test`: **6/6** pass · Admin Android JUnit: **26/26** pass · Client Flutter: **24/24** pass (`0` issues) |

---

## 4. Việc chưa xong và lý do

| Việc | Lý do thật (không viết "không đủ thời gian") | Hướng xử lý | Hạn mới |
| :--- | :--- | :--- | :---: |
| Số commit cá nhân của Phan Thị Anh Thư mới đạt 10/15 | Bạn gộp nhiều thay đổi trong 1 lần commit lớn và một phần thao tác nhầm nhánh `main` trước khi dọn | Anh Thư mở PR từ nhánh `client-flutter` rà soát bảng ca kiểm thử, ảnh chụp bổ sung cho bản `v1.4` và hoàn thiện slide phần mình (≥ 5 commit thật) | Trước bảo vệ (22/12/2026) |
| Cài đặt bản Release `v1.4` (`versionCode = 5`) lên đủ 2 máy thật demo | Các lượt chạy thử trước đó bấm giờ trên `Pixel_8` với bản `v1.2`, sau đó nhóm vừa bổ sung AES-256-GCM JWT, luồng `HOAN_TAT` (`v1.3`) và rule mật khẩu mạnh (`v1.4`) | Build lại & cài sẵn 2 tệp APK Release `v1.4` lên 2 điện thoại thật, kiểm tra mạng 4G dự phòng trước buổi bảo vệ | Trước bảo vệ 1 ngày |

---

## 5. Vướng mắc cần giảng viên hoặc nhóm khác hỗ trợ

1. Không có vướng mắc chặn kỹ thuật; hệ thống 3 tầng (Backend Render + Supabase 14 bảng + 2 APK Release) đã thông suốt.
2. Lưu ý hạ tầng: Render gói Free ngủ sau 15 phút không có request → nhóm sẽ gọi đánh thức `GET /health` trước buổi bảo vệ 5 phút.

---

## 6. Cam kết cho giai đoạn chốt trước bảo vệ

| # | Việc | Người làm | Hạn | Tiêu chí coi là xong |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Bổ sung ≥ 5 commit thật qua PR (rà soát tài liệu, bảng test, slide bảo vệ) | Phan Thị Anh Thư | Trước bảo vệ 1 ngày | `git shortlog -sn --all` ghi nhận `AThuw293` ≥ 15 commits đã merge vào `main` |
| 2 | Bật Branch Protection trên GitHub cho nhánh `main` | Đỗ Lê Tuấn Đạt | Trước bảo vệ 1 ngày | Chụp ảnh cài đặt `Require a pull request before merging` trên GitHub |
| 3 | Tổng duyệt thuyết trình nhóm 12 phút (nối tiếp 2 lượt chạy thử kỹ thuật đã đạt) | Cả 4 thành viên | Trước bảo vệ 1 ngày | Tổng thời lượng 11–12 phút, không crash, chuyển mượt Admin → Client |
| 4 | Cài sẵn 2 tệp APK Release `v1.4` (`versionCode = 5`) lên 2 thiết bị thật + test 4G dự phòng | Nguyễn Nhật Duy & Bùi Quang Duy | Trước bảo vệ 1 ngày | Cả 2 máy mở trực tiếp bản Release `v1.4`, gọi API qua 4G thành công & sẵn 19 ảnh dự phòng |

---

## 7. Rút kinh nghiệm (mỗi người một câu)

| Thành viên | Việc nên tiếp tục làm | Việc nên dừng lại |
| :--- | :--- | :--- |
| **Đỗ Lê Tuấn Đạt** | Luôn chạy test E2E và cài thử APK Release trên máy ảo/máy thật trước khi bàn giao | Không chỉnh sửa sát giờ mà quên chạy lại test chéo cả 3 phân hệ |
| **Nguyễn Nhật Duy** | Kiểm tra kỹ luồng nghiệp vụ và phân quyền giữa `QUAN_TRI` và `DIEU_HANH` | Không đặt tên trường JSON khác chuẩn Backend gây lệch parse trên Android |
| **Phan Thị Anh Thư** | Chia nhỏ commit theo từng màn hình và tạo PR trên nhánh `client-flutter` | Không upload trực tiếp tệp từ máy lên nhánh `main` |
| **Bùi Quang Duy** | Ghi log rõ ràng các ca kiểm thử biên và đối chiếu công thức tính tiền với Backend | Không bỏ qua kiểm tra mất mạng lúc kéo làm mới danh sách |

---

**Thư ký:** Phan Thị Anh Thư &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; **Nhóm trưởng ký:** Đỗ Lê Tuấn Đạt  
*Tài liệu đặt tại `docs/BienBanSprint.md` theo chuẩn Lab A15 — INT4211.*
