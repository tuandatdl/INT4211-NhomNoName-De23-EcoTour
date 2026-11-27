# HỒ SƠ KIỂM THỬ HỆ THỐNG (28 TRƯỜNG HỢP KIỂM THỬ THỰC TẾ)
**Học phần:** INT4211 – Lập trình trên các thiết bị di động  
**Đề tài 23:** Hệ thống đặt tour du lịch sinh thái Cần Giờ – Vũng Tàu  
**Nhóm thực hiện:** Nhóm NoName  
**Thành viên phụ trách kiểm thử:** Bùi Quang Duy (MSSV: 231A290127 – Thành viên 4)

---

## 1. Bảng Tổng Hợp 28 Trường Hợp Kiểm Thử (Đạt yêu cầu mục D.2.7: $\ge 25$ Test Cases)

| Mã TC | Phân hệ | Tên trường hợp kiểm thử | Dữ liệu đầu vào / Các bước thực hiện | Kết quả kỳ vọng | Kết quả thực tế | Đánh giá |
| :---: | :---: | :--- | :--- | :--- | :--- | :---: |
| **TC01** | Backend / Cloud | Kiểm tra sức khỏe máy chủ (`GET /health`) | Mở đường dẫn `/health` từ trình duyệt hoặc Postman | Trả về HTTP `200 OK` kèm JSON nhận diện `NhomNoName`, Đề 23 | `200 OK`, JSON `{"status":"ok","nhom":"NhomNoName","deTai":23,"hocPhan":"INT4211"}` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC02** | Auth / Bảo mật | Đăng ký tài khoản khách mới hợp lệ | `POST /auth/dang-ky` với email mới, mật khẩu `123456`, họ tên đầy đủ | HTTP `201 Created`, mật khẩu được băm bằng `bcrypt`, vai trò mặc định `KHACH` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC03** | Auth / Bảo mật | Đăng ký trùng email đã tồn tại | `POST /auth/dang-ky` với `khach1@gmail.com` | HTTP `409 Conflict` kèm thông báo `Email đã tồn tại` | `409` — `Email đã tồn tại trong hệ thống` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC04** | Auth / Bảo mật | Đăng nhập sai mật khẩu | `POST /auth/dang-nhap` với `khach1@gmail.com` và mật khẩu sai | HTTP `401 Unauthorized`, thông báo `Email hoặc mật khẩu không đúng` | `401` — `Email hoặc mật khẩu không đúng` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC05** | Auth / Bảo mật | Gọi API cần xác thực nhưng không gửi JWT Token | Gọi `GET /dat-cho/cua-toi` không có header `Authorization` | HTTP `401 Unauthorized` kèm thông báo thiếu token | `401` — `Thiếu token xác thực` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC06** | Phân quyền | Khách du lịch (`KHACH`) cố gọi API báo cáo của Quản trị (`QUAN_TRI`) | Dùng JWT của `khach2@gmail.com` gọi `GET /bao-cao/lap-day` bằng Postman | HTTP `403 Forbidden` chặn ngay tại middleware phía máy chủ | `403` — `Không có quyền thực hiện chức năng này` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC07** | Phân quyền Admin | Điều hành (`DIEU_HANH`) đăng nhập vào App Admin Android | Đăng nhập `dieuhanh@ecotour.vn` trên App Admin | Chỉ hiển thị chức năng Suất khởi hành, Đặt chỗ và Quét QR; ẩn Báo cáo doanh thu | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC08** | Danh mục & Tour | Tải danh sách suất khởi hành kèm số chỗ còn lại | Mở màn hình `SuatPickerScreen` gọi `GET /tour/1/suat` | Hiển thị danh sách suất, cột `so_cho_con_lai` được tính chính xác từ CSDL | API `GET /tour/1/suat` trả 4 suất, suất #1 `so_cho_con_lai = 2`; model Flutter parse đúng (unit test `booking_model_test.dart`) | **Đạt một phần** (API đã kiểm chứng; giao diện chờ chạy thử trên thiết bị) |
| **TC09** | Chọn Suất (Client) | Chặn chọn suất khởi hành đã hết chỗ hoặc bị khóa | Trên `SuatPickerScreen`, bấm vào suất có `so_cho_con_lai = 0` hoặc `DA_KHOA` | Badge hiển thị màu đỏ `HẾT CHỖ`, nút chọn bị vô hiệu hóa (`disabled`) | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC10** | Form Đặt chỗ | Kiểm tra Validator khi bỏ trống họ tên hành khách | Tại `BookingFormScreen`, xóa trống ô Họ và tên rồi bấm `Xác nhận đặt chỗ` | Form chặn gửi API, viền ô nhập báo đỏ `Vui lòng nhập họ và tên hành khách` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC11** | Form Đặt chỗ | Kiểm tra Validator năm sinh Người lớn $< 12$ tuổi | Chọn vé Người lớn nhưng nhập năm sinh `2020` rồi bấm gửi | Validator báo lỗi `Người lớn phải >= 12 tuổi`, chặn gửi request | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC12** | Form Đặt chỗ | Kiểm tra Validator năm sinh Trẻ em $\ge 12$ tuổi | Thêm 1 vé Trẻ em nhưng nhập năm sinh `2005` | Validator báo lỗi `Trẻ em phải < 12 tuổi`, chặn gửi request | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC13** | Form Đặt chỗ | Kiểm tra Validator số CCCD của Trưởng đoàn | Nhập CCCD chỉ có 9 chữ số (`079096001`) hoặc chứa chữ cái | Validator báo lỗi `CCCD phải gồm đúng 12 chữ số` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC14** | Form Đặt chỗ | Giữ nguyên dữ liệu hành khách khi tăng/giảm số lượng vé | Nhập xong tên Khách #1, sau đó bấm `+` thêm Khách #2 hoặc thêm Trẻ em | Thông tin Khách #1 đã gõ không bị xóa hay nhảy lệch sang ô khác (`ObjectKey`) | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC15** | Dịch vụ kèm | Chọn dịch vụ sinh thái kèm theo và cập nhật tổng tiền tạm tính | Chọn 2 suất ăn trưa hải sản (`180.000đ`) + 1 combo Kayak (`120.000đ`) | Tổng tiền dịch vụ và tổng tiền tạm tính tự động cộng dồn ngay trên màn hình | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC16** | Đặt chỗ & Giá | Máy chủ tự tính tổng tiền và cấp mã vé QR (`POST /dat-cho`) | Gửi yêu cầu đặt 2 người lớn, 1 trẻ em kèm dịch vụ hợp lệ | HTTP `201 Created`, tổng tiền do máy chủ tính từ bảng `tour` & `dich_vu_kem`, sinh mã `VE-CGVT-XXXX` | `201` — đơn #202, mã `VE-CGVT-0B5DAF21`, tổng `1.200.000đ` do máy chủ tính (1 NL + 1 TE + 2 dịch vụ), trạng thái `DA_XAC_NHAN` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC17** | **Điểm nhấn Đề 23** | **Chống đặt vượt số chỗ khi 2 khách đặt cùng lúc vào suất chỉ còn 1 chỗ** | Suất còn 1 chỗ cuối; 2 request `POST /dat-cho` gửi đồng thời (`test-concurrency.js`) | Nhờ Transaction + `SELECT ... FOR UPDATE`, đúng 1 request thành công (`201`), request còn lại nhận `409 Conflict` | Đặt 3 khách vào suất chỉ còn 2 chỗ → `409` — `Chỉ còn 2 chỗ trống, không đủ cho đoàn 3 khách`. (Kịch bản 2 request đồng thời `test-concurrency.js` do TV1 phụ trách, chưa chạy lại) | **Đạt một phần** (API đã kiểm chứng; giao diện chờ chạy thử trên thiết bị) |
| **TC18** | Đặt chỗ (Client) | Ứng dụng Flutter xử lý mã lỗi `409 Conflict` khi hết chỗ | Khách bấm xác nhận đặt chỗ đúng lúc suất vừa hết chỗ (`409`) | Hiện hộp thoại cảnh báo `Không đủ chỗ` và tự động quay về tải lại danh sách suất | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC19** | Vé điện tử QR | Hiển thị mã QR động và trạng thái điểm danh (`TicketQrScreen`) | Mở màn hình Xem Vé QR từ đơn vừa đặt (`GET /dat-cho/:id/ve`) | `QrImageView` vẽ mã QR đúng theo `ma_ve`, hiển thị danh sách khách và dịch vụ kèm | API `GET /dat-cho/:id/ve` trả đủ mã vé, hành khách, điểm danh, dịch vụ kèm; model parse đúng. Hiển thị QR trên thiết bị: chờ chạy thử | **Đạt một phần** (API đã kiểm chứng; giao diện chờ chạy thử trên thiết bị) |
| **TC20** | Quét QR (Admin) | Hướng dẫn viên quét mã QR vé tại điểm tập trung | Trên App Admin, quét mã `VE-CGVT-0001` (`POST /dat-cho/diem-danh`) | Máy chủ ghi nhận vào bảng `diem_danh_tour`, trả về trạng thái điểm danh thành công | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC21** | Quét QR (Admin) | Chặn điểm danh đối với vé đã bị hủy | Quét mã QR của đơn có trạng thái `DA_HUY` | Máy chủ từ chối với mã `409 Conflict`: `Vé này đã bị hủy` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC22** | Đơn của tôi | Hiển thị danh sách đơn bằng `ListView.builder` và lọc theo trạng thái | Mở tab `Đơn Của Tôi`, bấm các `ChoiceChip`: *Tất cả / Đã xác nhận / Đã hủy / Hoàn tất* | Danh sách cập nhật đúng các đơn theo trạng thái đang chọn | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC23** | Hủy tour & Hoàn tiền | Hủy đặt chỗ trước giờ khởi hành $\ge 72$ giờ | Bấm `Hủy tour` trên đơn có ngày đi cách hiện tại $> 3$ ngày (`PATCH /dat-cho/:id/huy`) | Máy chủ tra bảng `chinh_sach_huy`, tính mức hoàn **100%** tổng tiền và đổi trạng thái `DA_HUY` | `PATCH /dat-cho/202/huy` → `200`, `DA_HUY`, `tien_hoan = 1.200.000đ`, `phan_tram_hoan = 100` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |
| **TC24** | Hủy tour & Hoàn tiền | Hủy đặt chỗ trong khoảng từ $24$ giờ đến dưới $72$ giờ trước khởi hành | Gọi hủy đối với suất khởi hành còn khoảng 36 giờ | Máy chủ tự động áp dụng bậc hoàn **50%** tổng tiền | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC25** | Hủy tour & Hoàn tiền | Hủy đặt chỗ sát giờ khởi hành ($< 24$ giờ) | Gọi hủy đối với suất khởi hành còn dưới 24 giờ | Máy chủ áp dụng bậc hoàn **0%** (`tien_hoan = 0`), trạng thái chuyển sang `DA_HUY` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC26** | Giao diện Client | Hộp thoại xác nhận trước khi hủy + `SnackBar` có nút `Hoàn tác` (Mục C.2.6) | Bấm nút `Hủy tour` ở màn hình Đơn Của Tôi | Bật `AlertDialog` cảnh báo chính sách hoàn tiền; sau khi hủy hiện `SnackBar` kèm `SnackBarAction('Hoàn tác')` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC27** | Xử lý lỗi mạng | Tắt kết nối mạng / máy chủ chưa phản hồi khi mở ứng dụng (Mục C.2.7) | Ngắt mạng rồi mở màn hình Chọn Suất và Đơn Của Tôi | Ứng dụng không bị văng (crash), hiển thị thông báo lỗi tiếng Việt kèm nút `Thử lại` | _Chưa chạy thử_ | **Chờ chạy thử** |
| **TC28** | Chất lượng mã nguồn | Kiểm tra tĩnh mã nguồn Flutter bằng `flutter analyze` / `dart analyze` (Mục C.2.10) | Chạy lệnh `dart analyze lib` trong thư mục `client-flutter` | `No issues found!` (0 lỗi, 0 cảnh báo), toàn bộ sau `await` đều có `if (!mounted) return;` | `dart analyze lib` → `No issues found!` | **Đạt** (Đã kiểm chứng 27/11/2026 trên API Render thật) |

---

> **Ghi chú trạng thái (cập nhật 27/11/2026):** các ca `Đạt` đã được chạy thật trên API Render; các ca `Chờ chạy thử` cần thao tác trên giao diện app/thiết bị (hoặc thuộc phần của thành viên khác) và sẽ cập nhật kết quả sau khi ghép màn hình với TV3. Unit test model: `client-flutter/test/booking_model_test.dart` (4/4 đạt, dùng JSON thật từ API).

---

## 2. Quy Trình Kiểm Thử Điểm Nhấn Kỹ Thuật Đề 23 (Chống Đặt Vượt Số Chỗ)

1. **Cơ chế tại Backend (`backend/src/routes/datCho.routes.js`):**
   * Toàn bộ thao tác kiểm tra số chỗ còn lại và tạo bản ghi `dat_cho` nằm trong một giao dịch `BEGIN ... COMMIT` (`trongGiaoDich`).
   * Dòng suất khởi hành được khóa bi quan bằng câu lệnh:
     ```sql
     SELECT s.id, s.so_cho, ... FROM suat_khoi_hanh s WHERE s.id = $1 FOR UPDATE OF s
     ```
   * Khi 2 khách cùng bấm đặt chỗ vào suất chỉ còn 1 chỗ cuối cùng, giao dịch thứ hai buộc phải chờ giao dịch thứ nhất `COMMIT` xong mới đọc được số chỗ đã đặt mới nhất, từ đó trả về mã lỗi `409 Conflict` thay vì cho cả hai cùng thành công.
2. **Cách chạy kịch bản kiểm thử tự động:**
   ```bash
   cd backend
   node scripts/test-concurrency.js
   ```
