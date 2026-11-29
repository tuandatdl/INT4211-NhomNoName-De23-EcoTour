# TÀI LIỆU PHÂN TÍCH & ĐẶC TẢ YÊU CẦU NGHIỆP VỤ (BRD)
**Hệ thống Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu**

| Thuộc tính tài liệu | Thông tin chi tiết |
| :--- | :--- |
| **Mã đề tài & Học phần** | Đề tài 23 — Phát triển ứng dụng di động (INT4211) |
| **Đơn vị thực hiện** | **Nhóm NoName** (4 thành viên) |
| **Phiên bản tài liệu** | v2.0 — Chuẩn hóa đặc tả nghiệp vụ & luồng xử lý |
| **Trạng thái** | Đã chốt phân tích (Mốc Tuần 9) |
| **Phạm vi sản phẩm** | Ứng dụng Khách du lịch (Mobile), Ứng dụng Quản trị & Điều hành (Mobile), Hệ thống máy chủ & CSDL tập trung |

---

## Mục lục điều hướng
1. [Bối cảnh bài toán & Mục tiêu nghiệp vụ](#1-bối-cảnh-bài-toán--mục-tiêu-nghiệp-vụ)
2. [Phân công vai trò & Trách nhiệm dự án](#2-phân-công-vai-trò--trách-nhiệm-dự-án)
3. [Danh mục Quy tắc nghiệp vụ cốt lõi (Business Rules)](#3-danh-mục-quy-tắc-nghiệp-vụ-cốt-lõi-business-rules)
4. [Mô hình hóa chức năng (Use Case) & Đặc tả chi tiết](#4-mô-hình-hóa-chức-năng-use-case--đặc-tả-chi-tiết)
5. [Mô hình dữ liệu nghiệp vụ (ERD 13 Thực thể)](#5-mô-hình-dữ-liệu-nghiệp-vụ-erd-13-thực-thể)

---

## 1. Bối cảnh bài toán & Mục tiêu nghiệp vụ

Hoạt động tổ chức tour du lịch sinh thái tuyến **Cần Giờ – Vũng Tàu** có đặc thù đoàn khách đi theo khung giờ thủy triều, tàu cao tốc và giới hạn sức chứa nghiêm ngặt tại các khu bảo tồn (Rừng Sác, Đảo Khỉ, Vàm Sát). Việc quản lý thủ công qua sổ sách hoặc tin nhắn rời rạc dễ dẫn đến tình trạng bán vượt quá số ghế thực tế, sai lệch danh sách bảo hiểm hành khách và chậm trễ khâu điểm danh tại bến.

> [!IMPORTANT]
> **Mục tiêu cốt lõi của hệ thống:** Số hóa trọn vẹn vòng đời một chuyến du lịch sinh thái trên hai ứng dụng di động đồng bộ thời gian thực — giúp **Khách du lịch** chủ động tra cứu lịch trình, đặt chỗ theo đoàn và nhận vé QR tức thì; đồng thời giúp **Bộ phận Điều hành & Quản trị** kiểm soát quỹ chỗ chính xác tuyệt đối, quét vé lên xe/tàu nhanh chóng và theo dõi doanh thu minh bạch.

### Phạm vi người dùng hệ thống
* **Khách du lịch:** Tìm kiếm, lọc tour, xem lịch trình theo giờ, đặt tour cho cả đoàn kèm dịch vụ bổ sung, nhận vé điện tử QR, theo dõi lịch sử, hủy tour theo chính sách hoàn tiền và gửi đánh giá sau chuyến đi.
* **Nhân viên Điều hành / Hướng dẫn viên:** Theo dõi danh sách suất khởi hành được phân công, kiểm tra danh sách hành khách và sử dụng camera quét mã QR điểm danh khách tại điểm tập trung.
* **Quản trị viên hệ thống:** Toàn quyền quản lý danh mục điểm đến, tour, lịch trình, suất khởi hành, nhân sự hướng dẫn viên, xử lý đơn đặt chỗ và xem biểu đồ báo cáo tỷ lệ lấp đầy, doanh thu.

---

## 2. Phân công vai trò & Trách nhiệm dự án

| STT | Thành viên | MSSV | Vai trò | Phạm vi phụ trách chính |
| :---: | :--- | :---: | :---: | :--- |
| 1 | **Đỗ Lê Tuấn Đạt** | `231A290089` | Nhóm trưởng | Kiến trúc hệ thống, phân quyền bảo mật, nghiệp vụ đặt chỗ chống trùng lặp, hủy vé hoàn tiền, quét QR điểm danh, báo cáo biểu đồ & triển khai máy chủ Cloud |
| 2 | **Nguyễn Nhật Duy** | `231A010060` | Thành viên | Thiết kế CSDL 13 bảng, dữ liệu mẫu, nghiệp vụ quản lý danh mục Điểm đến, Tour, Lịch trình, Suất khởi hành & Hướng dẫn viên trên ứng dụng Quản trị |
| 3 | **Phan Thị Anh Thư** | `221A010146` | Thành viên | Trải nghiệm Khách hàng (Đăng ký/Đăng nhập, Khám phá & Lọc tour, Xem lịch trình chi tiết theo giờ, Đánh giá tour & hướng dẫn viên) |
| 4 | **Bùi Quang Duy** | `231A290127` | Thành viên | Luồng đặt chỗ Khách hàng (Chọn suất khởi hành, Khai báo danh sách hành khách, Dịch vụ kèm theo, Vé điện tử QR, Lịch sử & Hủy đặt chỗ, Kiểm thử tổng thể) |

---

## 3. Danh mục Quy tắc nghiệp vụ cốt lõi (Business Rules)

Toàn bộ hoạt động vận hành trên cả hai ứng dụng phải tuân thủ nghiêm ngặt 4 nhóm quy tắc kinh doanh sau:

| Mã quy tắc | Tên quy tắc nghiệp vụ | Nội dung áp dụng & Xử lý của hệ thống |
| :---: | :--- | :--- |
| **BR-01** | **Giữ chỗ tuần tự chống bán vượt ghế (Overbooking)** | Quỹ ghế của mỗi suất khởi hành là hữu hạn. Khi nhiều khách hàng bấm xác nhận đặt chỗ tại cùng một thời điểm, hệ thống xử lý tuần tự từng yêu cầu: kiểm tra quỹ chỗ thực tế còn lại trước khi chốt đơn. Nếu tổng số khách của đoàn vượt quá số ghế trống còn lại, hệ thống từ chối đơn và thông báo số chỗ thực tế để khách chọn suất khác. |
| **BR-02** | **Chính sách hoàn tiền tự động khi hủy tour** | Tiền hoàn được tính tự động dựa trên khoảng thời gian từ lúc khách xác nhận hủy đến giờ khởi hành niêm yết:<br>• **Báo hủy trước từ 72 giờ trở lên:** Hoàn **100%** tổng giá trị đơn.<br>• **Báo hủy trước từ 24 giờ đến dưới 72 giờ:** Hoàn **50%** tổng giá trị đơn.<br>• **Báo hủy sát giờ (dưới 24 giờ):** Hoàn **0%** (không hoàn tiền).<br>Ngay khi hủy thành công, số ghế của đoàn được giải phóng trở lại quỹ chỗ trống. |
| **BR-03** | **Phân quyền truy cập theo 3 vai trò** | • **Khách du lịch:** Chỉ được thao tác trên ứng dụng Khách hàng và chỉ xem/hủy được đơn đặt chỗ của chính mình.<br>• **Điều hành / HDV:** Chỉ truy cập các nghiệp vụ vận hành chuyến đi, xem danh sách khách và quét QR điểm danh.<br>• **Quản trị viên:** Toàn quyền thêm/sửa/xóa danh mục và xem báo cáo tài chính, tỷ lệ lấp đầy. |
| **BR-04** | **Kiểm soát vé điện tử QR một chiều** | Mỗi đơn đặt chỗ thành công được cấp một mã vé điện tử QR duy nhất cho cả đoàn. Vé **đã bị hủy** hoặc **đã điểm danh trước đó** sẽ bị hệ thống từ chối kèm cảnh báo đỏ khi quét lại tại điểm tập trung. |

---

## 4. Mô hình hóa chức năng (Use Case) & Đặc tả chi tiết

### 4.1. Sơ đồ Use Case tổng thể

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

### 4.2. Đặc tả chi tiết 6 Use Case trọng tâm

#### UC01 — Đăng nhập và Phân quyền sử dụng hệ thống
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Khách du lịch, Nhân viên Điều hành / Hướng dẫn viên, Quản trị viên hệ thống |
| **Mục tiêu nghiệp vụ** | Xác thực danh tính người dùng và điều hướng vào đúng giao diện chức năng theo thẩm quyền được cấp. |
| **Điều kiện tiên quyết** | Người dùng đã có tài khoản hợp lệ trên hệ thống và thiết bị có kết nối Internet. |
| **Luồng xử lý chính** | **1.** Người dùng mở ứng dụng tương ứng, nhập email và mật khẩu vào biểu mẫu rồi nhấn **Đăng nhập**.<br>**2.** Ứng dụng kiểm tra sơ bộ tính hợp lệ (không bỏ trống, đúng định dạng email).<br>**3.** Hệ thống đối chiếu thông tin đăng nhập với hồ sơ lưu trữ bảo mật.<br>**4.** Khi thông tin chính xác, hệ thống khởi tạo phiên làm việc hợp lệ và lưu trạng thái đăng nhập trên thiết bị.<br>**5.** Ứng dụng mở màn hình chính và tự động hiển thị đúng các chức năng tương ứng với vai trò của tài khoản. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Nhập thiếu hoặc sai định dạng:** Màn hình báo nhắc nhở ngay bên dưới ô nhập liệu bị lỗi trước khi gửi yêu cầu.<br>• **E1 — Sai email hoặc mật khẩu:** Hệ thống từ chối và báo *"Email hoặc mật khẩu không chính xác"* để bảo mật thông tin tài khoản.<br>• **E2 — Khách hàng đăng nhập nhầm vào ứng dụng Quản trị:** Hệ thống chặn truy cập và thông báo *"Tài khoản không có quyền truy cập hệ thống quản trị"*.<br>• **E3 — Phiên làm việc hết hạn:** Ứng dụng tự động đăng xuất an toàn và đưa người dùng về màn hình đăng nhập. |
| **Kết quả đầu ra** | Người dùng truy cập thành công vào đúng phân hệ nghiệp vụ; mọi thao tác sau đó đều được ghi nhận danh tính thực hiện. |

---

#### UC02 — Quản lý danh mục Tour, Lịch trình và Suất khởi hành
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Quản trị viên hệ thống |
| **Mục tiêu nghiệp vụ** | Thiết lập sản phẩm tour sinh thái, lịch trình từng khung giờ, mở chuyến khởi hành theo ngày và phân công hướng dẫn viên. |
| **Điều kiện tiên quyết** | Quản trị viên đã đăng nhập thành công vào ứng dụng Quản trị. |
| **Luồng xử lý chính** | **1.** Tại màn hình chính, Quản trị viên chọn phân hệ **Quản lý Tour**, **Quản lý Suất khởi hành** hoặc **Quản lý Hướng dẫn viên**.<br>**2.** Hệ thống tải và hiển thị danh sách dữ liệu hiện hành (tên tour, mức giá, ngày giờ xuất phát, điểm tập trung, sức chứa, HDV phụ trách).<br>**3.** Quản trị viên nhấn **Thêm mới** (hoặc chọn mục có sẵn để **Chỉnh sửa**) và điền thông tin vào biểu mẫu.<br>**4.** Quản trị viên nhấn **Lưu thông tin**; hệ thống kiểm tra tính hợp lệ (giá vé dương, số ghế nhận khách > 0, thời gian hợp lệ).<br>**5.** Hệ thống lưu dữ liệu mới, thông báo thành công và làm mới danh sách để đồng bộ sang ứng dụng Khách hàng. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Thao tác xóa dữ liệu:** Hệ thống luôn mở hộp thoại hỏi xác nhận lại trước khi xóa để tránh thao tác nhầm.<br>• **A2 — Xoay ngang màn hình khi đang nhập liệu:** Toàn bộ nội dung đang soạn thảo được giữ nguyên vẹn, không bị xóa trắng.<br>• **E1 — Nhập sai quy tắc số liệu:** Biểu mẫu giữ nguyên dữ liệu và cảnh báo tại ô nhập sai (giá âm, số ghế bằng 0, bỏ trống tên).<br>• **E2 — Mất kết nối mạng:** Hiển thị thông báo lỗi kết nối kèm nút **Thử lại**, không làm thoát ứng dụng. |
| **Kết quả đầu ra** | Danh mục tour, lịch trình và lịch khởi hành được cập nhật chính xác, sẵn sàng mở bán. |

---

#### UC03 — Tìm kiếm, Lọc tour và Xem lịch trình tham quan chi tiết
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Khách du lịch |
| **Mục tiêu nghiệp vụ** | Giúp khách hàng tra cứu, so sánh các gói tour Cần Giờ – Vũng Tàu và nắm rõ lịch trình từng giờ cùng số chỗ còn trống. |
| **Điều kiện tiên quyết** | Khách hàng mở ứng dụng Khách hàng trên thiết bị có kết nối Internet. |
| **Luồng xử lý chính** | **1.** Khách hàng mở màn hình **Khám phá Tour**; hệ thống hiển thị danh sách tour kèm hình ảnh, thời lượng và giá niêm yết.<br>**2.** Khách hàng tìm kiếm hoặc lọc nhanh theo khu vực (Cần Giờ, Vũng Tàu, Hồ Tràm...), khoảng giá hoặc số ngày.<br>**3.** Khách hàng chạm vào một tour quan tâm để mở trang **Chi tiết Tour**.<br>**4.** Hệ thống trình bày đầy đủ mô tả, giá vé người lớn/trẻ em, dịch vụ kèm theo, **lịch trình chi tiết theo khung giờ** và danh sách **ngày khởi hành sắp tới** kèm số chỗ trống thực tế. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Không có tour khớp điều kiện lọc:** Hiển thị thông báo thân thiện kèm nút **Xóa bộ lọc** để xem lại toàn bộ danh sách.<br>• **E1 — Hình ảnh tải chậm hoặc lỗi:** Hiển thị khung chờ mượt mà và tự thay thế bằng ảnh mặc định nếu đường dẫn lỗi.<br>• **E2 — Mất kết nối Internet:** Hiển thị thông báo mất mạng kèm nút **Tải lại**. |
| **Kết quả đầu ra** | Khách hàng nắm rõ thông tin chi phí, lịch trình và quỹ chỗ trống để tiến hành đặt tour. |

---

#### UC04 — Đặt tour theo đoàn và Giữ chỗ an toàn chống trùng lặp
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Khách du lịch |
| **Mục tiêu nghiệp vụ** | Đặt tour cho cá nhân hoặc cả đoàn, khai báo danh sách hành khách, chọn dịch vụ bổ sung và nhận vé QR mà không bao giờ bán vượt số ghế. |
| **Điều kiện tiên quyết** | Khách hàng đã đăng nhập và chọn một suất khởi hành đang ở trạng thái **Đang nhận khách** còn đủ chỗ trống. |
| **Luồng xử lý chính** | **1.** Từ trang chi tiết tour, khách hàng chọn ngày khởi hành và nhấn **Đặt tour ngay**.<br>**2.** Khách hàng chọn số lượng vé **Người lớn**, **Trẻ em** và nhập thông tin từng hành khách (họ tên, năm sinh, CCCD) phục vụ bảo hiểm chuyến đi.<br>**3.** Khách hàng tích chọn thêm các dịch vụ bổ sung nếu cần (ăn hải sản, thuê xe đạp, vé cano...) và xem bảng tạm tính tự động cập nhật.<br>**4.** Khách hàng kiểm tra thông tin và nhấn **Xác nhận đặt chỗ**.<br>**5.** Hệ thống áp dụng quy tắc **BR-01 (giữ chỗ tuần tự)**: khóa quỹ ghế của chuyến đi trong tích tắc, kiểm tra lần cuối tổng khách đoàn so với số ghế trống thực tế.<br>**6.** Khi đủ chỗ, hệ thống tự tính lại tổng tiền theo giá gốc niêm yết, lưu đơn đặt chỗ, phát hành **mã vé điện tử QR duy nhất** và trừ ngay số ghế khỏi quỹ trống.<br>**7.** Ứng dụng mở trang **Vé điện tử QR** để khách hàng lưu giữ. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **E1 — Tranh chấp chỗ (Nhiều đoàn đặt cùng lúc dẫn đến hết ghế):** Hệ thống chốt đơn cho đoàn bấm trước; đoàn bấm sau nhận thông báo rõ ràng về số chỗ còn lại không đủ cho cả đoàn và được gợi ý chọn ngày khác.<br>• **E2 — Thiếu thông tin hành khách:** Biểu mẫu báo lỗi ngay tại dòng bị bỏ trống và không gửi đơn đi.<br>• **A1 — Xóa nhầm dịch vụ đi kèm:** Thanh thông báo phía dưới hiện nút **Hoàn tác** trong vài giây để khôi phục lại ngay. |
| **Kết quả đầu ra** | Đơn đặt tour được ghi nhận nhất quán, quỹ ghế trống cập nhật tức thì và khách hàng nhận được vé điện tử QR hợp lệ. |

---

#### UC05 — Hủy đơn đặt tour và Tự động tính tiền hoàn theo chính sách
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Khách du lịch, Quản trị viên hệ thống |
| **Mục tiêu nghiệp vụ** | Hủy đơn đặt chỗ khi khách thay đổi kế hoạch, tự động tính tiền hoàn minh bạch và giải phóng chỗ trống cho chuyến đi. |
| **Điều kiện tiên quyết** | Đơn đặt tour đang ở trạng thái **Đã xác nhận** và chuyến đi chưa khởi hành. |
| **Luồng xử lý chính** | **1.** Người dùng mở danh sách đơn đặt chỗ, chọn đơn cần hủy và nhấn **Hủy đặt chỗ**.<br>**2.** Hệ thống mở hộp thoại xác nhận nêu rõ quy định hoàn tiền để người dùng cân nhắc.<br>**3.** Sau khi người dùng nhấn **Xác nhận hủy**, hệ thống đối chiếu thời điểm hủy với giờ khởi hành theo quy tắc **BR-02** (hoàn 100%, 50% hoặc 0%).<br>**4.** Hệ thống chuyển trạng thái đơn sang **Đã hủy**, ghi nhận số tiền hoàn, tự động cộng trả số ghế của đoàn vào quỹ chỗ trống và thông báo kết quả. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Người dùng đổi ý:** Nhấn **Đóng / Quay lại** trên hộp thoại xác nhận, vé giữ nguyên trạng thái.<br>• **E1 — Đơn đã hủy hoặc đã điểm danh:** Nút hủy tự động ẩn; hệ thống từ chối mọi thao tác hủy lặp lại.<br>• **E2 — Thao tác trên đơn không chính chủ:** Hệ thống kiểm tra quyền sở hữu và từ chối yêu cầu trái phép. |
| **Kết quả đầu ra** | Đơn chuyển sang trạng thái Đã hủy, tiền hoàn được tính đúng bậc chính sách và chỗ trống được mở bán lại ngay lập tức. |

---

#### UC06 — Quét mã QR vé điện tử điểm danh tại điểm tập trung
| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Nhân viên Điều hành / Hướng dẫn viên, Quản trị viên hệ thống |
| **Mục tiêu nghiệp vụ** | Kiểm soát nhanh chóng, chính xác hành khách lên xe/tàu bằng mã QR, chống dùng vé giả hoặc vé đã hủy. |
| **Điều kiện tiên quyết** | Nhân viên đã đăng nhập ứng dụng Quản trị và cấp quyền camera cho thiết bị. |
| **Luồng xử lý chính** | **1.** Tại bến tập trung, nhân viên mở chức năng **Quét QR vé điểm danh** và nhấn **Mở Camera quét mã**.<br>**2.** Nhân viên hướng khung quét vào mã QR trên điện thoại trưởng đoàn khách hàng.<br>**3.** Ứng dụng đọc mã vé và gửi thông tin kiểm tra lên hệ thống trung tâm.<br>**4.** Hệ thống áp dụng quy tắc **BR-04**: xác minh vé hợp lệ, chưa hủy và chưa từng quét trước đó, sau đó ghi nhận thời gian điểm danh.<br>**5.** Màn hình hiển thị thông báo **Điểm danh thành công** kèm tên trưởng đoàn và sĩ số người lớn/trẻ em để mời khách lên xe/tàu. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Trời nắng gắt camera khó đọc mã:** Nhân viên nhập trực tiếp chuỗi mã vé in bên dưới QR vào ô nhập thủ công và nhấn **Xác nhận điểm danh**.<br>• **E1 — Vé đã bị hủy:** Hệ thống phát cảnh báo đỏ không cho khách lên xe/tàu.<br>• **E2 — Vé bị quét trùng lặp:** Hệ thống báo *"Vé này đã được điểm danh trước đó"* để hướng dẫn viên kiểm soát đúng sĩ số thực tế.<br>• **E3 — Mã vé không tồn tại:** Hệ thống báo không tìm thấy thông tin vé. |
| **Kết quả đầu ra** | Lịch sử hành khách lên xe/tàu được cập nhật theo thời gian thực trước giờ xuất phát. |

---

## 5. Mô hình dữ liệu nghiệp vụ (ERD 13 Thực thể)

Để phục vụ toàn bộ 6 luồng nghiệp vụ trên, cơ sở dữ liệu được tổ chức thành **13 thực thể** chia làm 4 cụm chức năng rõ ràng:

* **Cụm 1 — Tài khoản & Nhân sự (2 bảng):** `nguoi_dung` (lưu thông tin và vai trò của Khách hàng, Điều hành, Quản trị viên) và `huong_dan_vien` (hồ sơ chuyên môn, chứng chỉ và trạng thái sẵn sàng dẫn đoàn của hướng dẫn viên).
* **Cụm 2 — Sản phẩm Tour & Lịch trình (4 bảng):** `diem_den` (các điểm sinh thái Cần Giờ, Vũng Tàu...), `tour` (thông tin gói tour, giá niêm yết), `lich_trinh` (chi tiết hoạt động theo từng khung giờ) và `dich_vu_kem` (các dịch vụ bổ sung như ăn uống, thuê xe đạp, cano).
* **Cụm 3 — Vận hành Chuyến đi & Đặt chỗ (5 bảng):** `suat_khoi_hanh` (từng chuyến đi cụ thể theo ngày giờ và quỹ ghế tối đa), `dat_cho` (đơn đặt tour, mã vé QR, tổng tiền, tiền hoàn), `hanh_khach` (danh sách thành viên trong đoàn phục vụ bảo hiểm), `dat_dich_vu` (chi tiết dịch vụ bổ sung khách chọn) và `diem_danh_tour` (nhật ký quét mã QR lên xe/tàu).
* **Cụm 4 — Chính sách & Phản hồi sau chuyến đi (2 bảng):** `chinh_sach_huy` (bảng quy định mức phần trăm hoàn tiền theo mốc thời gian) và `danh_gia` (điểm sao và nhận xét của khách hàng đối với tour và hướng dẫn viên).

> [!NOTE]
> **Tính toàn vẹn dữ liệu:** Toàn bộ 13 thực thể được chuẩn hóa và liên kết chặt chẽ bằng khóa chính (`PK`), khóa ngoại (`FK`) và khóa duy nhất (`UK`), đảm bảo truy vết xuyên suốt từ lúc khách đặt vé đến khi hoàn tất điểm danh và đánh giá chuyến đi.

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
