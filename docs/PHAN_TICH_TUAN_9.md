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

### Đặc tả chi tiết 6 Use Case cốt lõi (Góc nhìn Nghiệp vụ & Trải nghiệm người dùng)

#### 1. UC01 – Đăng nhập và Phân quyền sử dụng hệ thống
- **Mô tả nghiệp vụ:** Cho phép người dùng truy cập vào đúng không gian làm việc phù hợp với vai trò thực tế của mình trong công ty du lịch (Khách hàng đặt tour trên ứng dụng di động dành cho khách; Nhân viên điều hành và Quản trị viên làm việc trên ứng dụng quản lý nội bộ).
- **Tác nhân tham gia:** Khách du lịch, Nhân viên Điều hành / Hướng dẫn viên, Quản trị viên hệ thống.
- **Điều kiện tiên quyết:** Người dùng đã được cấp tài khoản hoặc đã đăng ký thành viên trên hệ thống và thiết bị đang có kết nối Internet.
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Người dùng mở ứng dụng tương ứng (Ứng dụng Khách hàng hoặc Ứng dụng Quản trị), nhập địa chỉ email và mật khẩu cá nhân vào biểu mẫu đăng nhập, sau đó nhấn nút **Đăng nhập**.
  2. Hệ thống kiểm tra sơ bộ tính hợp lệ của thông tin vừa nhập (đảm bảo không bỏ trống và đúng định dạng email) trước khi gửi yêu cầu xác thực.
  3. Hệ thống đối chiếu thông tin tài khoản với dữ liệu hồ sơ người dùng được lưu trữ bảo mật.
  4. Khi thông tin trùng khớp, hệ thống ghi nhận phiên làm việc hợp lệ, tự động lưu trạng thái đăng nhập trên thiết bị để người dùng không phải nhập lại mật khẩu trong những lần mở ứng dụng tiếp theo.
  5. Ứng dụng chuyển người dùng vào màn hình chính và tự động hiển thị các chức năng đúng với thẩm quyền: Quản trị viên thấy toàn bộ chức năng quản lý và báo cáo doanh thu; Nhân viên điều hành chỉ thấy các chức năng phục vụ vận hành chuyến đi và điểm danh khách; Khách hàng thấy giao diện khám phá và đặt tour.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Bỏ trống hoặc nhập sai định dạng email:* Ngay khi người dùng nhấn nút đăng nhập, màn hình hiển thị thông báo nhắc nhở trực tiếp bên dưới ô nhập liệu bị thiếu/sai để người dùng bổ sung ngay lập tức.
  - *Tình huống 2 – Nhập sai email hoặc mật khẩu:* Hệ thống từ chối truy cập và hiển thị thông báo chung *"Email hoặc mật khẩu không chính xác"* nhằm bảo vệ quyền riêng tư tài khoản, tránh tiết lộ email nào đã tồn tại trong hệ thống.
  - *Tình huống 3 – Khách hàng cố tình đăng nhập vào ứng dụng Quản trị:* Hệ thống phát hiện tài khoản không thuộc bộ phận vận hành nội bộ nên lập tức chặn truy cập và thông báo *"Tài khoản không có quyền truy cập hệ thống quản trị"*.
  - *Tình huống 4 – Phiên đăng nhập hết hạn hoặc bị thu hồi quyền:* Trong quá trình sử dụng, nếu phiên làm việc không còn hiệu lực, hệ thống tự động đăng xuất an toàn và đưa người dùng quay lại màn hình đăng nhập.
- **Kết quả đạt được (Hậu điều kiện):** Người dùng đăng nhập thành công vào đúng phân hệ được cấp phép, mọi thao tác nghiệp vụ sau đó đều được ghi nhận danh tính người thực hiện.

---

#### 2. UC02 – Quản lý danh mục Tour, Lịch trình và Suất khởi hành
- **Mô tả nghiệp vụ:** Giúp Quản trị viên xây dựng sản phẩm du lịch sinh thái Cần Giờ – Vũng Tàu (mô tả điểm đến, giá vé người lớn/trẻ em, lịch trình tham quan theo từng khung giờ), mở các chuyến khởi hành theo ngày và phân công hướng dẫn viên phụ trách từng đoàn.
- **Tác nhân tham gia:** Quản trị viên hệ thống.
- **Điều kiện tiên quyết:** Quản trị viên đã đăng nhập thành công vào ứng dụng Quản trị.
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Tại màn hình chính của ứng dụng Quản trị, Quản trị viên chọn phân hệ cần thao tác: **Quản lý Tour du lịch**, **Quản lý Suất khởi hành** hoặc **Quản lý Hướng dẫn viên**.
  2. Hệ thống tải và hiển thị danh sách dữ liệu hiện có một cách trực quan (tên tour, mức giá, ngày giờ khởi hành, điểm tập trung, số ghế tối đa và hướng dẫn viên phụ trách).
  3. Quản trị viên nhấn nút **Thêm mới** (hoặc chọn một mục có sẵn để **Chỉnh sửa**), sau đó điền đầy đủ thông tin nghiệp vụ vào biểu mẫu.
  4. Quản trị viên nhấn **Lưu thông tin**. Hệ thống kiểm tra tính hợp lệ của dữ liệu (giá vé phải lớn hơn 0, số chỗ nhận khách phải là số dương, thời gian khởi hành hợp lệ).
  5. Hệ thống lưu thông tin mới vào cơ sở dữ liệu trung tâm, hiển thị thông báo xác nhận lưu thành công và làm mới danh sách để đồng bộ ngay sang ứng dụng của khách hàng.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Thao tác xóa dữ liệu:* Khi Quản trị viên nhấn nút **Xóa** một tour hoặc suất khởi hành, hệ thống luôn hiển thị hộp thoại hỏi xác nhận lại một lần nữa để tránh thao tác bấm nhầm gây mất dữ liệu. Chỉ khi Quản trị viên xác nhận đồng ý thì hệ thống mới tiến hành xóa (hoặc khóa ngừng nhận khách nếu đã có đơn đặt).
  - *Tình huống 2 – Xoay ngang màn hình khi đang nhập liệu dài:* Nếu Quản trị viên xoay ngang điện thoại trong lúc đang soạn nội dung mô tả tour hoặc lịch trình, toàn bộ chữ đã nhập vẫn được giữ nguyên vẹn trên màn hình, không bị mất dữ liệu.
  - *Tình huống 3 – Nhập sai quy tắc nghiệp vụ:* Nếu Quản trị viên nhập giá vé âm, bỏ trống tên tour hoặc nhập số chỗ bằng 0, hệ thống sẽ giữ nguyên biểu mẫu và bôi đỏ cảnh báo tại ô sai để chỉnh sửa.
  - *Tình huống 4 – Mất kết nối mạng tạm thời:* Hệ thống hiển thị biểu tượng đang tải trong lúc chờ phản hồi; nếu mạng bị ngắt, ứng dụng thông báo lỗi kết nối và cung cấp nút **Thử lại** để thao tác tiếp mà không bị thoát ứng dụng.
- **Kết quả đạt được (Hậu điều kiện):** Danh mục tour, lịch trình và lịch khởi hành được cập nhật chính xác, sẵn sàng mở bán cho khách du lịch.

---

#### 3. UC03 – Tìm kiếm, Lọc tour và Xem lịch trình tham quan chi tiết
- **Mô tả nghiệp vụ:** Hỗ trợ khách du lịch dễ dàng tra cứu, so sánh các gói tour sinh thái Cần Giờ – Vũng Tàu theo nhu cầu cá nhân (điểm đến, ngân sách, thời lượng chuyến đi) và xem rõ lịch trình từng giờ trước khi quyết định đặt chỗ.
- **Tác nhân tham gia:** Khách du lịch.
- **Điều kiện tiên quyết:** Khách hàng mở ứng dụng Khách hàng trên điện thoại có kết nối Internet (khách có thể xem trước danh sách tour mà chưa cần đăng nhập).
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Khách hàng mở màn hình **Khám phá Tour**, hệ thống hiển thị danh sách các tour du lịch sinh thái nổi bật kèm hình ảnh minh họa, thời lượng (1 ngày, 2 ngày 1 đêm...) và mức giá niêm yết.
  2. Khách hàng sử dụng thanh tìm kiếm hoặc bộ lọc nhanh theo khu vực (Rừng Sác Cần Giờ, Đảo Khỉ, Biển Vũng Tàu, Hồ Tràm...), khoảng giá hoặc số ngày đi. Danh sách tự động thu gọn theo đúng tiêu chí đã chọn.
  3. Khách hàng chạm vào một tour quan tâm để mở trang **Chi tiết Tour**.
  4. Hệ thống trình bày đầy đủ thông tin: mô tả trải nghiệm sinh thái, giá vé người lớn và trẻ em, các dịch vụ đi kèm, **lịch trình chi tiết theo từng ngày và khung giờ**, cùng danh sách các **ngày khởi hành sắp tới** hiển thị rõ số chỗ còn trống thực tế.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Không tìm thấy tour phù hợp bộ lọc:* Khi khách chọn điều kiện lọc quá hẹp khiến không có tour nào khớp, màn hình hiển thị thông báo thân thiện *"Không tìm thấy tour phù hợp với lựa chọn của bạn"* kèm nút **Xóa bộ lọc** để quay về danh sách đầy đủ.
  - *Tình huống 2 – Hình ảnh tour tải chậm hoặc lỗi đường dẫn:* Trong lúc chờ tải ảnh, khung hình hiển thị hiệu ứng chờ mượt mà; nếu ảnh bị lỗi kết nối, hệ thống tự thay thế bằng ảnh minh họa mặc định để giao diện luôn cân đối.
  - *Tình huống 3 – Mất kết nối Internet:* Ứng dụng thông báo không thể tải danh sách tour mới nhất và hiển thị nút **Tải lại** khi có mạng trở lại.
- **Kết quả đạt được (Hậu điều kiện):** Khách hàng nắm đầy đủ thông tin chi phí, lịch trình và tình trạng chỗ trống để chuyển sang bước đặt tour.

---

#### 4. UC04 – Đặt tour theo đoàn và Giữ chỗ an toàn chống trùng lặp
- **Mô tả nghiệp vụ:** Cho phép khách hàng đặt tour cho cá nhân hoặc cả gia đình/đoàn thể, khai báo danh sách thành viên đi cùng, chọn thêm dịch vụ bổ sung và nhận ngay vé điện tử mã QR. Hệ thống đảm bảo tuyệt đối không bao giờ bán vượt quá số ghế thực tế của chuyến đi ngay cả khi có nhiều người bấm đặt cùng một giây.
- **Tác nhân tham gia:** Khách du lịch.
- **Điều kiện tiên quyết:** Khách hàng đã đăng nhập vào ứng dụng và chọn một suất khởi hành đang ở trạng thái **Đang nhận khách** có đủ số chỗ trống.
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Từ trang chi tiết tour, khách hàng chọn ngày khởi hành mong muốn và nhấn nút **Đặt tour ngay**.
  2. Tại biểu mẫu đặt chỗ, khách hàng chọn số lượng vé **Người lớn**, **Trẻ em** và nhập thông tin từng hành khách trong đoàn (họ tên, năm sinh, số CCCD/giấy tờ tùy thân) để phục vụ bảo hiểm du lịch và thủ tục lên tàu/xe.
  3. Khách hàng tích chọn thêm các dịch vụ tùy chọn nếu có nhu cầu (ví dụ: suất ăn hải sản nâng cao, thuê xe đạp xuyên rừng, vé cano tham quan) và xem bảng tạm tính tổng chi phí tự động cập nhật trên màn hình.
  4. Khách hàng kiểm tra lại toàn bộ thông tin và nhấn **Xác nhận đặt chỗ**.
  5. Hệ thống kích hoạt cơ chế **giữ chỗ tuần tự**: tạm khóa quỹ ghế của chuyến đi trong tích tắc, kiểm tra lại lần cuối xem tổng số khách của đoàn có vượt quá số chỗ thực tế còn lại hay không.
  6. Khi đủ chỗ, hệ thống tự động tính toán lại tổng tiền chuẩn xác dựa trên bảng giá niêm yết gốc, tạo đơn đặt chỗ mới, phát hành **mã vé điện tử duy nhất kèm mã QR** cho cả đoàn và trừ ngay số ghế tương ứng khỏi quỹ chỗ trống của chuyến đi.
  7. Màn hình chuyển sang trang **Vé điện tử QR** để khách hàng lưu giữ hoặc xuất trình khi khởi hành.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Nhiều khách hàng bấm đặt cùng lúc dẫn đến hết chỗ (Tranh chấp chỗ):* Giả sử chuyến đi chỉ còn 22 ghế trống nhưng có 2 đoàn (mỗi đoàn 20 khách) bấm đặt tại cùng một thời điểm. Cơ chế giữ chỗ tuần tự sẽ xử lý đoàn bấm trước thành công (còn lại 2 ghế), ngay sau đó kiểm tra tới đoàn thứ hai và tự động từ chối giao dịch kèm thông báo rõ ràng: *"Rất tiếc, chuyến đi hiện chỉ còn 2 chỗ trống, không đủ cho đoàn 20 khách của bạn. Vui lòng chọn ngày khởi hành khác"*.
  - *Tình huống 2 – Bỏ sót hoặc nhập sai thông tin hành khách:* Nếu khách quên nhập họ tên thành viên hoặc nhập năm sinh không hợp lệ, biểu mẫu sẽ báo lỗi ngay tại dòng bị thiếu và không gửi đơn đi.
  - *Tình huống 3 – Thêm rồi xóa bớt dịch vụ đi kèm:* Khi khách lỡ tay xóa nhầm một dịch vụ bổ sung đã chọn, thanh thông báo phía dưới màn hình hiện nút **Hoàn tác** trong vài giây để khôi phục lại ngay.
- **Kết quả đạt được (Hậu điều kiện):** Đơn đặt tour được ghi nhận chính xác, quỹ chỗ trống được cập nhật tức thì và khách hàng sở hữu vé điện tử QR hợp lệ.

---

#### 5. UC05 – Hủy đơn đặt tour và Tự động tính tiền hoàn theo chính sách
- **Mô tả nghiệp vụ:** Cho phép khách hàng (hoặc Quản trị viên hỗ trợ khách) hủy đơn đặt tour khi thay đổi kế hoạch, đồng thời hệ thống tự động tính toán số tiền hoàn lại công bằng, minh bạch dựa trên mốc thời gian báo hủy trước giờ khởi hành.
- **Tác nhân tham gia:** Khách du lịch, Quản trị viên hệ thống.
- **Điều kiện tiên quyết:** Đơn đặt tour đang ở trạng thái **Đã xác nhận** và chuyến đi chưa khởi hành.
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Người dùng mở mục **Đơn đặt chỗ của tôi** (trên ứng dụng Khách) hoặc **Quản lý đặt chỗ** (trên ứng dụng Quản trị) để xem danh sách các vé đã đặt.
  2. Người dùng chọn đơn muốn hủy và nhấn nút **Hủy đặt chỗ**.
  3. Hệ thống hiển thị hộp thoại xác nhận nêu rõ quy định hoàn tiền để người dùng cân nhắc trước khi quyết định.
  4. Sau khi người dùng bấm **Xác nhận hủy**, hệ thống tự động tính khoảng thời gian từ lúc hủy đến giờ khởi hành của chuyến đi và đối chiếu với bảng chính sách hoàn tiền của công ty:
     - Báo hủy trước từ **72 giờ trở lên**: Hoàn **100%** giá trị đơn đặt.
     - Báo hủy trước từ **24 giờ đến dưới 72 giờ**: Hoàn **50%** giá trị đơn đặt.
     - Báo hủy sát giờ (**dưới 24 giờ**): Hoàn **0%** (không hoàn tiền).
  5. Hệ thống chuyển trạng thái đơn sang **Đã hủy**, ghi nhận số tiền hoàn tương ứng, tự động cộng trả lại số ghế của đoàn vào quỹ chỗ trống của chuyến đi để mở bán cho khách khác và hiển thị thông báo kết quả trên màn hình.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Người dùng đổi ý không hủy nữa:* Tại hộp thoại xác nhận, người dùng nhấn **Đóng / Quay lại**, hệ thống giữ nguyên trạng thái vé như cũ.
  - *Tình huống 2 – Đơn đã hủy trước đó hoặc khách đã điểm danh lên xe:* Nút hủy sẽ tự động ẩn đi; nếu có yêu cầu gửi trùng, hệ thống từ chối và thông báo *"Đơn đặt chỗ này không thể hủy do đã hủy trước đó hoặc đã hoàn tất"*.
  - *Tình huống 3 – Người dùng cố tình thao tác trên đơn của người khác:* Hệ thống kiểm tra quyền sở hữu đơn và từ chối mọi yêu cầu không chính chủ.
- **Kết quả đạt được (Hậu điều kiện):** Đơn đặt tour được hủy đúng quy trình, số tiền hoàn được tính toán minh bạch không sai sót và chỗ trống của suất tăng lại ngay lập tức.

---

#### 6. UC06 – Quét mã QR vé điện tử để điểm danh hành khách tại điểm tập trung
- **Mô tả nghiệp vụ:** Giúp hướng dẫn viên và nhân viên điều hành kiểm soát nhanh chóng, chính xác danh sách hành khách lên xe hoặc lên tàu cao tốc tại bến tập trung thông qua việc quét mã QR trên điện thoại của khách, thay thế việc dò danh sách giấy thủ công.
- **Tác nhân tham gia:** Nhân viên Điều hành / Hướng dẫn viên, Quản trị viên hệ thống.
- **Điều kiện tiên quyết:** Nhân viên đã đăng nhập vào ứng dụng Quản trị và cấp quyền sử dụng camera cho ứng dụng.
- **Luồng xử lý chính (Kịch bản thành công):**
  1. Tại điểm tập trung khởi hành, nhân viên điều hành mở chức năng **Quét QR vé điểm danh** trên ứng dụng Quản trị.
  2. Nhân viên nhấn **Mở Camera quét mã** và hướng khung quét vào màn hình vé điện tử QR trên điện thoại của trưởng đoàn khách hàng.
  3. Ứng dụng tự động nhận diện mã vé và gửi thông tin đối chiếu lên hệ thống trung tâm.
  4. Hệ thống xác minh vé hợp lệ (đúng chuyến đi, chưa bị hủy và chưa từng quét trước đó), ghi nhận thời gian điểm danh cùng danh tính nhân viên thực hiện.
  5. Màn hình ứng dụng hiển thị thông báo **Điểm danh thành công** kèm thông tin chi tiết của đoàn (tên trưởng đoàn, tổng số người lớn và trẻ em) để hướng dẫn viên mời khách lên xe/tàu.
- **Các tình huống rẽ nhánh & Ngoại lệ (Luồng phụ):**
  - *Tình huống 1 – Trời nắng gắt, màn hình khách bị lóa hoặc camera không quét được:* Nhân viên có thể gõ trực tiếp mã vé in bên dưới mã QR (ví dụ: `VE-CGVT-0001`) vào ô nhập mã thủ công và nhấn **Xác nhận điểm danh** để xử lý tương tự.
  - *Tình huống 2 – Vé đã bị hủy trước đó:* Hệ thống phát cảnh báo đỏ *"Vé này đã bị hủy, không hợp lệ để lên xe/tàu"*, ngăn chặn trường hợp khách đã hoàn tiền nhưng vẫn sử dụng ảnh chụp vé cũ.
  - *Tình huống 3 – Mã vé bị quét lặp lại nhiều lần:* Nếu một người trong đoàn đưa lại mã QR đã được trưởng đoàn quét trước đó, hệ thống báo *"Vé này đã được điểm danh trước đó"* để hướng dẫn viên kiểm tra đúng sĩ số thực tế, tránh nhầm lẫn.
  - *Tình huống 4 – Mã vé không tồn tại:* Hệ thống báo *"Không tìm thấy thông tin mã vé trên hệ thống"*.
- **Kết quả đạt được (Hậu điều kiện):** Toàn bộ lịch sử khách lên xe/tàu được cập nhật theo thời gian thực, giúp bộ phận điều hành nắm chắc sĩ số thực tế trước giờ xuất phát.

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
