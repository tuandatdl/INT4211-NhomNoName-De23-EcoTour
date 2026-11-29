# HỒ SƠ MỐC TUẦN 9: CHỐT PHÂN TÍCH HỆ THỐNG
**Học phần:** INT4211 - Phát triển ứng dụng di động và phân tán  
**Đề tài:** Đề 23 - Hệ thống đặt tour du lịch sinh thái Cần Giờ – Vũng Tàu  
**Nhóm thực hiện:** Nhóm NoName  

---

## 1. Danh sách thành viên & Phân công nhiệm vụ chính thức (Nhóm NoName)

| STT | Mã nhóm | MSSV | Họ và tên | Vai trò | Phân công nhiệm vụ chi tiết |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 1 | Nhóm NoName | **231A290089** | **Đỗ Lê Tuấn Đạt** | Nhóm trưởng / Backend & Admin Lead | - Thiết kế kiến trúc Backend Express.js & xác thực JWT<br>- Xây dựng API đặt chỗ với Transaction ACID + `SELECT ... FOR UPDATE` chống vượt số chỗ<br>- Xây dựng API hủy tour & tính tiền hoàn tự động, API báo cáo tỷ lệ lấp đầy & doanh thu<br>- Triển khai hạ tầng Backend lên Render / Supabase<br>- App Admin: Tính năng quét mã QR vé điểm danh & biểu đồ thống kê doanh thu |
| 2 | Nhóm NoName | **231A010060** | **Nguyễn Nhật Duy** | Thành viên / Database & Admin Dev | - Thiết kế CSDL PostgreSQL Supabase (`schema.sql` 13 bảng & `seed.sql` dữ liệu mẫu chuẩn Đề 23)<br>- Xây dựng RESTful API quản lý danh mục tour, điểm đến, lịch trình chi tiết<br>- App Admin: Giao diện quản lý danh sách tour, lịch trình theo giờ, suất khởi hành, phân công hướng dẫn viên và quản lý dịch vụ kèm |
| 3 | Nhóm NoName | **221A010146** | **Phan Thị Anh Thư** | Thành viên / Client Mobile Dev | - App Client (Flutter): Module xác thực người dùng (Đăng ký, Đăng nhập JWT, Lưu token bảo mật)<br>- App Client: Giao diện duyệt tour, tìm kiếm & bộ lọc đa tiêu chí (địa điểm Cần Giờ / Vũng Tàu, số ngày, khoảng giá)<br>- App Client: Màn hình chi tiết tour, hiển thị lịch trình theo mốc giờ trực quan, thông báo nhắc giờ tập trung<br>- App Client: Giao diện gửi đánh giá sao và nhận xét cho tour & HDV sau chuyến đi |
| 4 | Nhóm NoName | **231A290127** | **Bùi Quang Duy** | Thành viên / Client Mobile Dev | - App Client (Flutter): Quy trình đặt chỗ tour (chọn suất khởi hành theo lịch, chọn số lượng vé người lớn/trẻ em)<br>- App Client: Form nhập thông tin danh sách hành khách & chọn dịch vụ sinh thái đi kèm<br>- App Client: Màn hình hiển thị vé điện tử kèm mã QR Code động phục vụ check-in tại bến/xe<br>- App Client: Quản lý lịch sử các đơn đặt chỗ, tra cứu trạng thái và thao tác hủy đặt chỗ kèm xem số tiền hoàn |

---

## 2. Sơ đồ Use Case tổng thể hệ thống (11 Use Case - Đề 23)

Hệ thống phục vụ 3 nhóm tác nhân chính:
1. **`KHACH` (Khách du lịch):** Tìm kiếm tour sinh thái, đặt chỗ, lưu vé QR, đánh giá.
2. **`DIEU_HANH` (Điều hành / Hướng dẫn viên):** Quét mã QR check-in, xem danh sách hành khách theo suất.
3. **`QUAN_TRI` (Quản trị viên):** Quản trị danh mục tour, điều phối suất khởi hành, theo dõi doanh thu và tỷ lệ lấp đầy.

```mermaid
flowchart LR
    subgraph TacNhan["Tác nhân"]
        KHACH["Khách du lịch\n(KHACH)"]
        DIEU_HANH["Điều hành / Hướng dẫn viên\n(DIEU_HANH)"]
        QUAN_TRI["Quản trị viên\n(QUAN_TRI)"]
    end

    subgraph HeThongEcoTour["Hệ thống Đặt Tour Sinh Thái Cần Giờ - Vũng Tàu"]
        UC01["UC01: Đăng ký / Đăng nhập / Quản lý tài khoản"]
        UC02["UC02: Duyệt, tìm kiếm & lọc tour sinh thái"]
        UC03["UC03: Xem chi tiết tour & lịch trình theo mốc giờ"]
        UC04["UC04: Chọn suất khởi hành, dịch vụ kèm & đặt chỗ"]
        UC05["UC05: Quản lý vé điện tử QR & lịch sử đặt tour"]
        UC06["UC06: Hủy đặt chỗ & nhận tiền hoàn theo chính sách"]
        UC07["UC07: Đánh giá chất lượng tour & hướng dẫn viên"]
        UC08["UC08: Quét mã QR điểm danh hành khách lên xe/tàu"]
        UC09["UC09: Xem danh sách hành khách & lịch dẫn tour"]
        UC10["UC10: Quản lý tour, lịch trình, suất & dịch vụ đi kèm"]
        UC11["UC11: Báo cáo tỷ lệ lấp đầy, doanh thu & thống kê"]
    end

    %% Tác nhân Khách du lịch
    KHACH --> UC01
    KHACH --> UC02
    KHACH --> UC03
    KHACH --> UC04
    KHACH --> UC05
    KHACH --> UC06
    KHACH --> UC07

    %% Tác nhân Điều hành / HDV
    DIEU_HANH --> UC01
    DIEU_HANH --> UC08
    DIEU_HANH --> UC09

    %% Tác nhân Quản trị viên
    QUAN_TRI --> UC01
    QUAN_TRI --> UC10
    QUAN_TRI --> UC11
```

### Đặc tả chi tiết 6 Use Case cốt lõi (Luồng chính & Luồng phụ / Ngoại lệ)

#### 1. UC01 – Đăng nhập & Phân quyền theo vai trò
- **Tác nhân:** Quản trị viên (`QUAN_TRI`), Điều hành/HDV (`DIEU_HANH`), Khách du lịch (`KHACH`).
- **Tiền điều kiện:** Người dùng đã có tài khoản trong bảng `nguoi_dung` và thiết bị có kết nối Internet.
- **Luồng chính (Main Flow):**
  1. Người dùng nhập email và mật khẩu trên màn hình đăng nhập rồi bấm nút Đăng nhập.
  2. Ứng dụng kiểm tra hợp lệ dữ liệu đầu vào và gửi yêu cầu `POST /auth/dang-nhap` lên Backend.
  3. Backend tìm tài khoản theo email, đối chiếu mật khẩu với `mat_khau_hash` bằng `bcrypt.compare`.
  4. Backend phát hành JWT Token chứa `{ id, vaiTro }` (hạn 7 ngày) và trả về cùng thông tin người dùng (`200 OK`).
  5. Ứng dụng lưu token cục bộ (`SharedPreferences` / `shared_preferences`) và điều hướng vào màn hình chính hiển thị đúng chức năng theo vai trò.
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *A1 (Nhập thiếu/sai định dạng):* Ứng dụng chặn gửi request và báo lỗi ngay tại ô nhập liệu.
  - *E1 (Sai email hoặc mật khẩu):* Backend trả về `401 Unauthorized` với thông báo chung *"Email hoặc mật khẩu không đúng"* (không làm lộ email tồn tại).
  - *E2 (Sai vai trò trên App Admin):* Tài khoản `KHACH` đăng nhập App Admin sẽ bị từ chối truy cập; mọi API quản trị đều bị middleware `choPhep` phía Backend chặn với mã `403 Forbidden`.
  - *E3 (Token hết hạn):* Khi gọi API nhận mã `401`, ứng dụng tự xóa phiên đăng nhập và quay về màn hình Đăng nhập.
- **Hậu điều kiện:** Phiên làm việc được xác thực hợp lệ, mọi yêu cầu tiếp theo tự động đính kèm header `Authorization: Bearer <token>`.

#### 2. UC02 – Quản lý Tour, Lịch trình & Suất khởi hành (App Admin)
- **Tác nhân:** Quản trị viên (`QUAN_TRI`).
- **Tiền điều kiện:** Đã đăng nhập App Admin với vai trò `QUAN_TRI`.
- **Luồng chính (Main Flow):**
  1. Quản trị viên chọn mục Quản lý Tour, Suất khởi hành hoặc Hướng dẫn viên trên `MainActivity`.
  2. Ứng dụng gọi API (`GET /tour`, `GET /tour/:id/suat`, `GET /huong-dan-vien`) và hiển thị danh sách qua `RecyclerView`.
  3. Quản trị viên bấm thêm mới hoặc chọn mục cần sửa, điền thông tin (tên tour, giá người lớn/trẻ em, ngày đi, giờ tập trung, số chỗ, HDV) và bấm Lưu.
  4. Backend kiểm tra quyền `QUAN_TRI`, xác thực dữ liệu, lưu vào PostgreSQL (Supabase) bằng truy vấn tham số hóa `$1, $2` và trả về kết quả thành công.
  5. Ứng dụng hiển thị thông báo `Toast`/`Snackbar` và tải lại danh sách mới nhất.
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *A1 (Thao tác Xóa):* Quản trị viên bấm Xóa $\rightarrow$ Ứng dụng bắt buộc hiện hộp thoại xác nhận `AlertDialog`. Nếu chọn Hủy thì đóng hộp thoại; nếu Xác nhận thì gọi API `DELETE`.
  - *A2 (Xoay ngang màn hình khi nhập form):* Dữ liệu đang nhập dở được bảo toàn qua `onSaveInstanceState`, không bị xóa trắng.
  - *E1 (Dữ liệu không hợp lệ):* Giá âm, số chỗ $\le 0$ hoặc bỏ trống trường bắt buộc $\rightarrow$ Chặn gửi ở client và trả `400 Bad Request` ở server.
  - *E2 (Mất mạng / Render đang khởi động):* Hiện `ProgressBar` trong tối đa 90 giây; nếu thất bại thì báo lỗi mạng và hiện nút Thử lại, không văng ứng dụng.
- **Hậu điều kiện:** Dữ liệu Tour/Suất được đồng bộ tức thì trên Supabase và hiển thị ngay trên App Client Flutter.

#### 3. UC03 – Duyệt, Lọc Tour & Xem lịch trình chi tiết (App Client)
- **Tác nhân:** Khách du lịch (`KHACH`).
- **Tiền điều kiện:** Ứng dụng Flutter kết nối được API Backend.
- **Luồng chính (Main Flow):**
  1. Khách mở màn hình Khám phá Tour; ứng dụng gọi `GET /tour` một lần trong `initState()` và hiển thị bằng `ListView.builder`.
  2. Khách lọc tour theo điểm đến (Cần Giờ / Vũng Tàu), mức giá hoặc số ngày.
  3. Khách chọn một tour cụ thể để xem mô tả, ảnh (`Image.network` có `loadingBuilder` và `errorBuilder`), lịch trình theo ngày/giờ (`GET /tour/:id/lich-trinh`) và các suất khởi hành kèm `so_cho_con_lai` (`GET /tour/:id/suat`).
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *A1 (Không có kết quả lọc):* Hiển thị thông báo trạng thái trống thân thiện kèm nút xóa bộ lọc.
  - *E1 (Lỗi tải ảnh từ URL):* `errorBuilder` tự động hiển thị icon/ảnh dự phòng, không vỡ bố cục.
  - *E2 (Lỗi kết nối mạng):* Hiển thị thông báo lỗi kèm nút Thử lại.
- **Hậu điều kiện:** Khách nắm rõ lịch trình, giá vé và số chỗ còn trống trước khi đặt tour.

#### 4. UC04 – Đặt chỗ chống vượt số chỗ (Điểm nhấn kỹ thuật Đề 23)
- **Tác nhân:** Khách du lịch (`KHACH`).
- **Tiền điều kiện:** Khách đã đăng nhập (`KHACH`) và chọn một suất khởi hành đang ở trạng thái `NHAN_KHACH`.
- **Luồng chính (Main Flow):**
  1. Khách nhập danh sách hành khách (họ tên, năm sinh, CCCD, loại vé `NGUOI_LON`/`TRE_EM`) và chọn dịch vụ kèm theo (ăn trưa, thuê xe đạp, vé cano...).
  2. Form Flutter kiểm tra hợp lệ bằng `validator`, sau đó gửi `POST /dat-cho` lên Backend.
  3. Backend mở giao dịch ACID (`BEGIN`) và khóa dòng suất khởi hành bằng `SELECT ... FROM suat_khoi_hanh ... WHERE id = $1 FOR UPDATE OF s`.
  4. Backend tính tổng số chỗ đã đặt (`trang_thai != 'DA_HUY'`), xác nhận `tongKhachDoan <= soChoConLai`.
  5. Backend tự tính `tong_tien` từ giá gốc trong CSDL (bỏ qua mọi giá tiền do client gửi lên), sinh mã vé duy nhất `VE-CGVT-XXXXXXXX`, lưu vào `dat_cho`, `hanh_khach`, `dat_dich_vu`, rồi `COMMIT` và trả về `201 Created`.
  6. App Client hiển thị Vé điện tử dạng mã QR cho cả đoàn.
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *E1 (Nhiều người đặt cùng lúc / Vượt số chỗ còn lại):* Nhờ khóa dòng `FOR UPDATE`, giao dịch đến sau phải chờ giao dịch trước hoàn tất. Khi kiểm tra thấy `tongKhachDoan > soChoConLai`, Backend thực hiện `ROLLBACK` và trả về `409 Conflict` kèm số chỗ còn lại thực tế.
  - *E2 (Suất đã khóa hoặc đã hủy):* Backend `ROLLBACK` và trả về `409 Conflict`.
  - *E3 (Dữ liệu hành khách/dịch vụ sai):* Form chặn tại client; nếu gửi thẳng qua Postman thì Backend trả `400 Bad Request`.
- **Hậu điều kiện:** Đơn đặt chỗ và mã vé QR được lưu nhất quán, tuyệt đối không xảy ra tình trạng đặt quá số chỗ (Overbooking).

#### 5. UC05 – Hủy đặt tour & Tính tiền hoàn tự động
- **Tác nhân:** Khách du lịch (`KHACH`), Quản trị viên (`QUAN_TRI`).
- **Tiền điều kiện:** Đơn đặt chỗ tồn tại và đang ở trạng thái `DA_XAC_NHAN`.
- **Luồng chính (Main Flow):**
  1. Người dùng mở danh sách đơn đặt chỗ và bấm nút Hủy đặt chỗ.
  2. Ứng dụng hiển thị hộp thoại xác nhận; sau khi đồng ý, gửi `PATCH /dat-cho/:id/huy`.
  3. Backend mở giao dịch có khóa dòng `FOR UPDATE OF dc`, tính số giờ từ thời điểm hủy đến giờ khởi hành của suất.
  4. Backend đối chiếu bảng `chinh_sach_huy` ($\ge 72$ giờ hoàn 100%, $24\text{–}72$ giờ hoàn 50%, $< 24$ giờ hoàn 0%) để tính `tien_hoan`.
  5. Backend cập nhật `trang_thai = 'DA_HUY'`, `tien_hoan`, `COMMIT` và trả về `200 OK` (số chỗ tự động được giải phóng).
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *A1 (Người dùng hủy thao tác):* Bấm Đóng trên hộp thoại xác nhận (hoặc chọn Hoàn tác trên `SnackBar` đối với thao tác xóa dịch vụ kèm phía Flutter).
  - *E1 (Đơn đã hủy hoặc đã hoàn tất):* Backend từ chối và trả về `409 Conflict`.
  - *E2 (Khách cố hủy đơn của người khác):* Backend kiểm tra `khach_id != req.nguoiDung.id` và trả về `403 Forbidden`.
- **Hậu điều kiện:** Trạng thái đơn chuyển thành `DA_HUY`, số tiền hoàn được ghi nhận chính xác và chỗ trống của suất tăng lại tương ứng.

#### 6. UC06 – Quét QR vé điểm danh tại điểm tập trung (App Admin)
- **Tác nhân:** Quản trị viên (`QUAN_TRI`), Điều hành/HDV (`DIEU_HANH`).
- **Tiền điều kiện:** Nhân viên đã đăng nhập App Admin và có quyền truy cập camera (hoặc nhập mã vé thủ công).
- **Luồng chính (Main Flow):**
  1. Nhân viên mở màn hình Quét QR điểm danh (`QuetQrDiemDanhActivity`) và đưa mã QR trên App Client của khách vào khung camera (ZXing).
  2. Ứng dụng đọc chuỗi `ma_ve` và gửi `POST /diem-danh-tour` (hoặc `POST /dat-cho/diem-danh`) lên Backend.
  3. Backend kiểm tra vé hợp lệ, chưa bị hủy và chưa điểm danh.
  4. Backend ghi nhận thời điểm và `nguoi_quet_id` vào bảng `diem_danh_tour` và trả về `201 Created` kèm danh sách hành khách trong đoàn.
  5. App Admin hiển thị kết quả điểm danh thành công.
- **Luồng phụ & Ngoại lệ (Alternative / Exception Flow):**
  - *A1 (Nhập mã vé thủ công):* Khi ánh sáng yếu hoặc camera không đọc được QR, nhân viên nhập trực tiếp mã vé (ví dụ `VE-CGVT-0001`) vào ô nhập liệu và bấm Xác nhận.
  - *E1 (Mã vé không tồn tại):* Backend trả về `404 Not Found`.
  - *E2 (Vé đã bị hủy):* Backend trả về `409 Conflict` cảnh báo không cho khách lên xe/tàu.
  - *E3 (Vé đã được điểm danh trước đó):* Hệ thống thông báo đoàn đã check-in, chống quét trùng lặp.
- **Hậu điều kiện:** Lịch sử điểm danh hành khách được lưu vết đầy đủ trên CSDL.

---

## 3. Sơ đồ Thực thể - Quan hệ (ERD 13 Bảng)

Cơ sở dữ liệu được chuẩn hóa và thiết kế tối ưu trên PostgreSQL với 13 bảng thực thể nghiệp vụ:

```mermaid
erDiagram
    nguoi_dung ||--o| huong_dan_vien : "thong_tin_hdv"
    nguoi_dung ||--o{ dat_cho : "dat_cho"
    nguoi_dung ||--o{ diem_danh_tour : "nguoi_quet_qr"

    tour ||--o{ lich_trinh : "co_lich_trinh"
    diem_den ||--o{ lich_trinh : "dia_diem"

    tour ||--o{ suat_khoi_hanh : "co_suat"
    huong_dan_vien ||--o{ suat_khoi_hanh : "dan_doan"

    suat_khoi_hanh ||--o{ dat_cho : "chua_don"
    dat_cho ||--o{ hanh_khach : "danh_sach_khach"
    dat_cho ||--o{ dat_dich_vu : "su_dung_dich_vu"
    dich_vu_kem ||--o{ dat_dich_vu : "phan_loai"

    dat_cho ||--o{ diem_danh_tour : "checkin_ve"
    hanh_khach ||--o| diem_danh_tour : "duoc_diem_danh"

    dat_cho ||--o| danh_gia : "phan_hoi"

    nguoi_dung {
        int id PK
        string email UK
        string mat_khau_hash
        string ho_ten
        string sdt
        string vai_tro
        timestamp tao_luc
    }

    diem_den {
        int id PK
        string ten
        string khu_vuc
        text mo_ta
        numeric vi_do
        numeric kinh_do
        string anh_url
    }

    tour {
        int id PK
        string ten
        text mo_ta
        int so_ngay
        numeric gia_nguoi_lon
        numeric gia_tre_em
        string anh_url
        string trang_thai
    }

    lich_trinh {
        int id PK
        int tour_id FK
        int ngay_thu
        int thu_tu
        string gio
        text hoat_dong
        int diem_den_id FK
    }

    huong_dan_vien {
        int id PK
        int nguoi_dung_id FK
        string ho_ten
        string ngon_ngu
        string chung_chi
        string sdt
    }

    suat_khoi_hanh {
        int id PK
        int tour_id FK
        date ngay_di
        string gio_tap_trung
        string diem_tap_trung
        string phuong_tien
        int so_cho
        int hdv_id FK
        string trang_thai
    }

    dat_cho {
        int id PK
        int suat_id FK
        int khach_id FK
        int so_nguoi_lon
        int so_tre_em
        numeric tong_tien
        numeric tien_hoan
        string ma_ve UK
        string trang_thai
        timestamp dat_luc
    }

    hanh_khach {
        int id PK
        int dat_cho_id FK
        string ho_ten
        int nam_sinh
        string cccd
        string loai_ve
    }

    dich_vu_kem {
        int id PK
        string ten
        numeric gia
        string don_vi
    }

    dat_dich_vu {
        int id PK
        int dat_cho_id FK
        int dich_vu_id FK
        int so_luong
    }

    diem_danh_tour {
        int id PK
        int dat_cho_id FK
        int hanh_khach_id FK
        timestamp thoi_diem
        int nguoi_quet_id FK
    }

    chinh_sach_huy {
        int id PK
        int so_gio_truoc UK
        int phan_tram_hoan
    }

    danh_gia {
        int id PK
        int dat_cho_id FK
        int so_sao_tour
        int so_sao_hdv
        text noi_dung
        string anh_url
        timestamp tao_luc
    }
```

---

## 4. Tóm tắt giải pháp kỹ thuật chính

1. **Chống vượt số chỗ (Overbooking Prevention):**
   - Áp dụng Transaction trong PostgreSQL với mức cô lập mạnh, sử dụng câu lệnh `SELECT so_cho FROM suat_khoi_hanh WHERE id = $1 FOR UPDATE`.
   - Tính toán trực tiếp số ghế đã đặt bằng lệnh tổng hợp:
     `SELECT COALESCE(SUM(so_nguoi_lon + so_tre_em), 0) FROM dat_cho WHERE suat_id = $1 AND trang_thai != 'DA_HUY'`.
   - Nếu `so_cho_con_lai < so_nguoi_lon + so_tre_em`, hệ thống tự động Rollback và trả về HTTP Status `409 Conflict`.

2. **Chính sách hoàn tiền khi hủy tour:**
   - Tra cứu bảng `chinh_sach_huy` theo khoảng thời gian còn lại tính từ thời điểm hủy đến `ngay_di` + `gio_tap_trung`.
   - Tính toán chính xác giá trị `tien_hoan` và cập nhật trạng thái đơn đặt thành `DA_HUY`.

3. **Vé điện tử QR & Check-in:**
   - Mã vé định dạng chuẩn duy nhất (ví dụ: `ECO-YYYYMMDD-XXXX`), mã hóa thành chuỗi QR.
   - Ứng dụng Admin quét mã, kiểm tra và lưu lịch sử vào bảng `diem_danh_tour` kèm ID người quét và mốc thời gian thực.
