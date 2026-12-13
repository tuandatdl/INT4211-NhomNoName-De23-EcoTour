-- =============================================================================
-- INT4211: Hệ thống đặt tour du lịch sinh thái Cần Giờ – Vũng Tàu (Đề 23)
-- Nhóm NoName - Dữ liệu mẫu khởi tạo chuẩn định lượng Đề 23 (backend/seed.sql)
-- Mật khẩu chung cho tất cả tài khoản: 123456
-- Bcrypt Hash: $2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y
-- =============================================================================

-- Dọn dẹp dữ liệu cũ trước khi nạp lại
TRUNCATE TABLE danh_gia, diem_danh_tour, dat_dich_vu, dich_vu_kem, hanh_khach, dat_cho, chinh_sach_huy, suat_khoi_hanh, huong_dan_vien, lich_trinh, tour, diem_den, nguoi_dung RESTART IDENTITY CASCADE;

-- =============================================================================
-- 1. NẠP NGƯỜI DÙNG (Bao gồm 4 tài khoản chính của Nhóm NoName + HDV + Khách)
-- =============================================================================
INSERT INTO nguoi_dung (email, mat_khau_hash, ho_ten, sdt, vai_tro, tao_luc) VALUES
-- 4 Tài khoản chính theo phân công Đề 23
('admin@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Đỗ Lê Tuấn Đạt', '0901234567', 'QUAN_TRI', NOW() - INTERVAL '30 days'),
('dieuhanh@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Nguyễn Nhật Duy', '0902345678', 'DIEU_HANH', NOW() - INTERVAL '30 days'),
('khach1@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Phan Thị Anh Thư', '0903456789', 'KHACH', NOW() - INTERVAL '30 days'),
('khach2@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Bùi Quang Duy', '0904567890', 'KHACH', NOW() - INTERVAL '30 days'),

-- 7 Hướng dẫn viên khác (đủ 8 HDV theo yêu cầu Đề 23)
('hdv2@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Trần Hoàng Nam', '0911223344', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv3@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Lê Thị Mai Hương', '0912334455', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv4@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Phạm Quốc Bảo', '0913445566', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv5@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Vũ Minh Tuấn', '0914556677', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv6@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Hoàng Thị Yến', '0915667788', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv7@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Đặng Văn Khoa', '0916778899', 'DIEU_HANH', NOW() - INTERVAL '25 days'),
('hdv8@ecotour.vn', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Nguyễn Quỳnh Nga', '0917889900', 'DIEU_HANH', NOW() - INTERVAL '25 days'),

-- Danh sách khách hàng mẫu bổ sung để phát sinh 200 lượt đặt chỗ
('khach3@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Lê Văn An', '0931000003', 'KHACH', NOW() - INTERVAL '20 days'),
('khach4@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Trần Thị Bình', '0931000004', 'KHACH', NOW() - INTERVAL '20 days'),
('khach5@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Nguyễn Văn Cường', '0931000005', 'KHACH', NOW() - INTERVAL '20 days'),
('khach6@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Phạm Thị Dung', '0931000006', 'KHACH', NOW() - INTERVAL '20 days'),
('khach7@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Võ Hoàng Em', '0931000007', 'KHACH', NOW() - INTERVAL '20 days'),
('khach8@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Đặng Thúy Giang', '0931000008', 'KHACH', NOW() - INTERVAL '20 days'),
('khach9@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Dương Văn Hải', '0931000009', 'KHACH', NOW() - INTERVAL '20 days'),
('khach10@gmail.com', '$2a$10$5Kacplp2NkM7g6W7AZZWxe7SP8XNRZMMp0T8D3kGTvIilCB/LcV8y', 'Đinh Thị Kiều', '0931000010', 'KHACH', NOW() - INTERVAL '20 days');

-- =============================================================================
-- 2. NẠP 8 HƯỚNG DẪN VIÊN DU LỊCH
-- =============================================================================
INSERT INTO huong_dan_vien (nguoi_dung_id, ho_ten, ngon_ngu, chung_chi, sdt) VALUES
(2, 'Nguyễn Nhật Duy', 'Tiếng Việt, Tiếng Anh', 'Thẻ HDV Quốc tế số INT-79-001', '0902345678'),
(5, 'Trần Hoàng Nam', 'Tiếng Việt, Tiếng Anh', 'Thẻ HDV Nội địa số DOM-79-002', '0911223344'),
(6, 'Lê Thị Mai Hương', 'Tiếng Việt, Tiếng Pháp', 'Thẻ HDV Quốc tế số INT-79-003', '0912334455'),
(7, 'Phạm Quốc Bảo', 'Tiếng Việt, Tiếng Anh', 'Thẻ HDV Nội địa số DOM-79-004', '0913445566'),
(8, 'Vũ Minh Tuấn', 'Tiếng Việt, Tiếng Nhật', 'Thẻ HDV Quốc tế số INT-79-005', '0914556677'),
(9, 'Hoàng Thị Yến', 'Tiếng Việt, Tiếng Anh', 'Thẻ HDV Nội địa số DOM-79-006', '0915667788'),
(10, 'Đặng Văn Khoa', 'Tiếng Việt, Tiếng Trung', 'Thẻ HDV Quốc tế số INT-79-007', '0916778899'),
(11, 'Nguyễn Quỳnh Nga', 'Tiếng Việt, Tiếng Anh', 'Thẻ HDV Nội địa số DOM-79-008', '0917889900');

-- =============================================================================
-- 3. NẠP 10 ĐIỂM ĐẾN TẠI CẦN GIỜ – VŨNG TÀU
-- =============================================================================
INSERT INTO diem_den (id, ten, khu_vuc, mo_ta, vi_do, kinh_do, anh_url) VALUES
(1, 'Khu dự trữ sinh quyển Rừng ngập mặn Cần Giờ', 'Cần Giờ', 'Lá phổi xanh của TP.HCM với hệ động thực vật ngập mặn phong phú và kênh rạch nguyên sơ.', 10.4284000, 106.8856000, 'https://images.unsplash.com/photo-1528046652967-217fde4a4529?auto=format&fit=crop&w=900&q=80'),
(2, 'Khu du lịch Đảo Khỉ Cần Giờ (Lâm viên Cần Giờ)', 'Cần Giờ', 'Nơi sinh sống tự nhiên của hơn 2.000 cá thể khỉ hoang dã thân thiện và đàn cá sấu hoa cà.', 10.4350000, 106.8790000, 'https://images.unsplash.com/photo-1540573133985-87b6da6d54a9?auto=format&fit=crop&w=900&q=80'),
(3, 'Khu di tích lịch sử Chiến khu Rừng Sác', 'Cần Giờ', 'Di tích lịch sử oai hùng của Trung đoàn 10 Đặc công Rừng Sác với mô hình tái hiện sống động.', 10.4215000, 106.8920000, 'https://images.unsplash.com/photo-1714577419068-45189e7bda58?auto=format&fit=crop&w=900&q=80'),
(4, 'Bãi biển 30/4 & Rừng phi lao Cần Giờ', 'Cần Giờ', 'Bãi biển phù sa tự nhiên dài phẳng lặng, thích hợp dạo bộ, cắm trại và ngắm hoàng hôn.', 10.4050000, 106.9200000, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80'),
(5, 'Lăng Ông Thủy Tướng Cần Thạnh', 'Cần Giờ', 'Địa điểm văn hóa tín ngưỡng miền biển, nơi lưu giữ bộ xương cá voi khổng lồ dài 12m.', 10.4080000, 106.9580000, 'https://images.unsplash.com/photo-1455863657512-1d074b587571?auto=format&fit=crop&w=900&q=80'),
(6, 'Mũi Nghinh Phong & Cổng Trời Vũng Tàu', 'Vũng Tàu', 'Mũi đất vươn mình đón gió bốn mùa, cảnh quan biển trời bao la ngoạn mục.', 10.3245000, 107.0845000, 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?auto=format&fit=crop&w=900&q=80'),
(7, 'Tượng Chúa Kitô Vua & Đỉnh Núi Nhỏ', 'Vũng Tàu', 'Biểu tượng của thành phố biển Vũng Tàu trên đỉnh Tao Phùng cao 170m so với mực nước biển.', 10.3262000, 107.0850000, 'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=900&q=80'),
(8, 'Ngọn Hải Đăng Vũng Tàu', 'Vũng Tàu', 'Ngọn hải đăng cổ nhất Việt Nam được người Pháp xây dựng, tầm nhìn toàn cảnh vịnh biển.', 10.3340000, 107.0750000, 'https://images.unsplash.com/photo-1522679056866-8dbbc8774a9d?auto=format&fit=crop&w=900&q=80'),
(9, 'Bạch Dinh (Villa Blanche)', 'Vũng Tàu', 'Biệt thự kiến trúc Pháp cổ kính bên sườn Núi Lớn, bao quanh bởi rừng cây hoa sứ cổ thụ.', 10.3540000, 107.0690000, 'https://images.unsplash.com/photo-1507224034696-5be003837d5d?auto=format&fit=crop&w=900&q=80'),
(10, 'Khu du lịch sinh thái Hồ Mây Núi Lớn', 'Vũng Tàu', 'Khu nghỉ dưỡng sinh thái trên đỉnh Núi Lớn với hệ thống cáp treo biển và rừng nguyên sinh mát mẻ.', 10.3630000, 107.0730000, 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=900&q=80');

SELECT setval('diem_den_id_seq', 10);

-- =============================================================================
-- 4. NẠP 17 TOUR DU LỊCH SINH THÁI
-- =============================================================================
INSERT INTO tour (id, ten, mo_ta, so_ngay, gia_nguoi_lon, gia_tre_em, anh_url, trang_thai) VALUES
(1, 'Khám phá Rừng Ngập Mặn Cần Giờ – Đảo Khỉ', 'Hành trình sinh thái 1 ngày hòa mình vào thiên nhiên hoang dã, tìm hiểu hệ sinh thái ngập mặn Cần Giờ.', 1, 550000, 350000, 'https://images.unsplash.com/photo-1528046652967-217fde4a4529?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(2, 'Về Nguồn Chiến Khu Rừng Sác – Chèo SUP Rừng Đước', 'Khám phá di tích lịch sử chiến sĩ đặc công Rừng Sác và trải nghiệm chèo thuyền SUP thể thao dưới tán rừng xanh mát.', 1, 650000, 420000, 'https://images.unsplash.com/photo-1714577419068-45189e7bda58?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(3, 'Trải nghiệm Sinh Thái Biển Cần Giờ & Thưởng Thức Hải Sản', 'Tận hưởng gió biển tại Bãi biển 30/4, tham quan làng nghề làm muối và thưởng thức hải sản Cần Giờ tươi ngon.', 1, 590000, 390000, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(4, 'Văn Hóa Làng Chài Cần Thạnh & Lăng Ông Thủy Tướng', 'Tìm hiểu phong tục tập quán ngư dân vùng duyên hải Cần Giờ, chiêm bái di cốt Cá Voi linh thiêng tại Lăng Ông.', 1, 490000, 320000, 'https://images.unsplash.com/photo-1455863657512-1d074b587571?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(5, 'Du Lịch Sinh Thái Cần Giờ 2N1Đ - Cắm Trại Đêm Bãi Biển', 'Hành trình 2 ngày 1 đêm trọn vẹn khám phá Rừng Sác, đốt lửa trại bãi biển ngắm bình minh trên biển Cần Giờ.', 2, 1350000, 890000, 'https://images.unsplash.com/photo-1510312305653-8ed496efae75?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(6, 'Tour Xanh Cần Giờ – Trồng Rừng Đước Bảo Vệ Môi Trường', 'Tour du lịch tình nguyện trồng cây xanh phục hồi rừng ngập mặn kết hợp giáo dục sinh thái bảo tồn đa dạng sinh học.', 1, 450000, 280000, 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(7, 'Hành Trình Sinh Thái Biển Vũng Tàu – Hải Đăng & Bạch Dinh', 'Tham quan ngọn hải đăng cổ, khám phá kiến trúc Bạch Dinh giữa rừng hoa sứ thơm ngát và thưởng ngoạn biển Bãi Trước.', 1, 680000, 450000, 'https://images.unsplash.com/photo-1522679056866-8dbbc8774a9d?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(8, 'Chinh Phục Đỉnh Núi Lớn – Khu Sinh Thái Cáp Treo Hồ Mây', 'Trải nghiệm cáp treo ngắm toàn cảnh thành phố biển Vũng Tàu, hòa mình vào không gian sinh thái Hồ Mây xanh mát.', 1, 850000, 550000, 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(9, 'Khám Phá Mũi Nghinh Phong – Bình Minh Trên Biển Vũng Tàu', 'Đón luồng gió mát lành tại Mũi Nghinh Phong, check-in Cổng Trời huyền ảo và dạo bộ trên những triền đá biển kỳ thú.', 1, 580000, 380000, 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(10, 'Vũng Tàu Xanh 2N1Đ – Núi Nhỏ, Tượng Chúa Kitô & Lặn Ngắm Biển', 'Kỳ nghỉ sinh thái 2 ngày 1 đêm leo núi rèn luyện sức khỏe, chiêm bái Tượng Chúa dang tay và tận hưởng biển Bãi Sau.', 2, 1450000, 950000, 'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(11, 'Trekking Sinh Thái Núi Dinh – Khám Phá Rừng & Suối Tiên', 'Hành trình leo núi hòa mình vào thiên nhiên hoang sơ, tắm suối mát lạnh và rèn luyện thể lực cuối tuần.', 1, 520000, 350000, 'https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(12, 'Liên Tuyến Cần Giờ – Vũng Tàu Đi Phà Biển Sinh Thái 2N1Đ', 'Chuyến du ngoạn độc đáo kết hợp hai vùng sinh thái ngập mặn Cần Giờ và thành phố biển Vũng Tàu qua chuyến phà vượt biển.', 2, 1690000, 1150000, 'https://images.unsplash.com/photo-1695457405799-dcee7ea40964?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(13, 'Tour Xe Đạp Sinh Thái Vòng Quanh Bờ Biển Vũng Tàu', 'Khám phá cung đường ven biển Trần Phú uốn lượn dưới tán bàng cổ thụ, hít thở không khí biển trong lành buổi sớm.', 1, 480000, 310000, 'https://images.unsplash.com/photo-1528784351875-d797d86873a1?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(14, 'Hoàng Hôn Cần Giờ – Đi Thuyền Gỗ Xem Đom Đóm Đêm Rừng Đước', 'Trải nghiệm ngắm hoàng hôn buông trên sông Lòng Tàu và ngắm đàn đom đóm thắp sáng rừng ngập mặn khi đêm về.', 1, 720000, 480000, 'https://images.unsplash.com/photo-1667488025201-b8dd5d209b8c?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(15, 'Vũng Tàu Nghỉ Dưỡng Sinh Thái & Trải Nghiệm Nông Trại Xanh', 'Chuyến đi nghỉ dưỡng phục hồi năng lượng, trải nghiệm thu hoạch trái cây sạch và tắm suối khoáng tự nhiên.', 2, 1550000, 990000, 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(16, 'Liên Tuyến Cần Giờ – Vũng Tàu 1 Ngày Bằng Tàu Cao Tốc Sinh Thái', 'Hành trình liên tuyến trọn ngày bằng tàu cao tốc kết nối Rừng Ngập Mặn Cần Giờ và biển xanh Vũng Tàu, check-in Đảo Khỉ và Mũi Nghinh Phong.', 1, 890000, 590000, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG'),
(17, 'Liên Tuyến Cần Giờ – Vũng Tàu 2N1Đ: Chiến Khu Rừng Sác & Hồ Mây', 'Khám phá di tích Chiến khu Rừng Sác Cần Giờ, vượt phà biển Tắc Xuất sang Vũng Tàu chinh phục đỉnh Núi Lớn Hồ Mây và Tượng Chúa Kitô Vua.', 2, 1850000, 1250000, 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?auto=format&fit=crop&w=900&q=80', 'HOAT_DONG');

SELECT setval('tour_id_seq', 17);

-- =============================================================================
-- 5. NẠP LỊCH TRÌNH CHI TIẾT CHO 17 TOUR (5-8 MỐC MỖI TOUR)
-- =============================================================================
INSERT INTO lich_trinh (tour_id, ngay_thu, thu_tu, gio, hoat_dong, diem_den_id) VALUES
-- Tour 1 (5 mốc - 1 Ngày)
(1, 1, 1, '07:00 - 07:30', 'Xe đón khách tại điểm hẹn trung tâm, dùng điểm tâm nhẹ và qua phà Bình Khánh tiến về Cần Giờ.', NULL),
(1, 1, 2, '08:45 - 11:15', 'Tham quan Khu bảo tồn Đảo Khỉ, xem xiếc khỉ vui nhộn, khu bảo tồn cá sấu hoa cà và dạo đường rừng đước.', 2),
(1, 1, 3, '11:30 - 13:00', 'Thưởng thức bữa trưa đặc sản miền biển Cần Giờ với lẩu cá dứa nấu măng chua, tôm sú rang muối và rau đọt choại.', NULL),
(1, 1, 4, '13:30 - 15:45', 'Đi xuồng máy len lỏi xuyên lõi Khu dự trữ sinh quyển Rừng ngập mặn Cần Giờ, quan sát đàn chim hoang dã.', 1),
(1, 1, 5, '16:00 - 18:00', 'Dừng chân mua khô cá dứa, xoài cát Cần Giờ tại chợ Hàng Dương trước khi lên xe về lại TP.HCM.', NULL),

-- Tour 2 (5 mốc - 1 Ngày)
(2, 1, 1, '06:45 - 07:30', 'Tập trung tại điểm hẹn, khởi hành đi Cần Giờ và nghe HDV phổ biến kỹ năng an toàn đường thủy.', NULL),
(2, 1, 2, '09:00 - 11:30', 'Lên cano rẽ sóng vào Căn cứ Chiến khu Rừng Sác, dâng hương tưởng niệm và tham quan sa bàn đặc công.', 3),
(2, 1, 3, '11:45 - 13:15', 'Dùng bữa trưa dân dã với cá nâu kho tiêu, nghêu hấp sả và canh chua cá ngát đặc trưng vùng ngập mặn.', NULL),
(2, 1, 4, '13:30 - 15:45', 'Huấn luyện kỹ thuật và trực tiếp chèo thuyền SUP thể thao dưới tán đước xanh mát trong Rừng ngập mặn.', 1),
(2, 1, 5, '16:00 - 17:45', 'Nghỉ ngơi thưởng thức dừa nước thốt nốt mát lạnh bên bến tàu trước khi khởi hành về TP.HCM.', NULL),

-- Tour 3 (5 mốc - 1 Ngày)
(3, 1, 1, '07:30 - 08:00', 'Xe đón đoàn tại TP.HCM, vượt sông Soài Rạp qua phà Bình Khánh hướng về vùng biển Duyên hải Cần Giờ.', NULL),
(3, 1, 2, '09:30 - 11:30', 'Dạo bộ trên bãi cát Bãi biển 30/4, check-in hàng phi lao rì rào gió biển và tham quan đồng muối địa phương.', 4),
(3, 1, 3, '11:45 - 13:30', 'Ghé chợ hải sản Hàng Dương tự tay chọn ghẹ hấp, ốc mỡ xào tỏi, hàu nướng mỡ hành và dùng bữa trưa tươi ngon.', 4),
(3, 1, 4, '14:00 - 15:45', 'Tự do tắm biển, chèo kayak ven bờ hoặc thư giãn võng đón gió biển trong lành tại khu du lịch.', 4),
(3, 1, 5, '16:00 - 18:00', 'Mua đặc sản yến sào, khô mực một nắng làm quà và khởi hành về lại điểm đón ban đầu.', NULL),

-- Tour 4 (5 mốc - 1 Ngày)
(4, 1, 1, '07:00 - 07:30', 'Đón khách tại trung tâm, di chuyển xuống thị trấn biển Cần Thạnh phía nam huyện đảo Cần Giờ.', NULL),
(4, 1, 2, '09:15 - 11:30', 'Chiêm bái Lăng Ông Thủy Tướng Cần Thạnh, tìm hiểu tín ngưỡng ngư dân và chiêm ngưỡng bộ xương cá Ông 12m.', 5),
(4, 1, 3, '11:45 - 13:15', 'Thưởng thức cơm trưa làng chài với canh chua cá khoai, mực xào thập cẩm và chả cá Cần Thạnh.', NULL),
(4, 1, 4, '13:30 - 15:45', 'Khám phá làng nghề làm muối truyền thống và đi bộ tìm hiểu hệ sinh thái rừng ngập mặn Cần Thạnh.', 1),
(4, 1, 5, '16:00 - 17:45', 'Ngắm bến tàu đánh cá chiều tại công viên Cần Thạnh, mua hải sản khô và lên xe về TP.HCM.', NULL),

-- Tour 5 (7 mốc - 2 Ngày 1 Đêm)
(5, 1, 1, '07:30 - 08:00', 'Xe đón khách tại TP.HCM, dùng điểm tâm sáng nhẹ trên đường tiến về Cần Giờ.', NULL),
(5, 1, 2, '09:30 - 12:30', 'Đi cano tham quan lõi Rừng ngập mặn Cần Giờ, ghé khu bảo tồn dơi nghệ và dùng cơm trưa sinh thái.', 1),
(5, 1, 3, '14:30 - 17:30', 'Nhận lều trại cao cấp tại Bãi biển 30/4, tham gia trò chơi teambuilding vận động bãi biển và ngắm hoàng hôn.', 4),
(5, 1, 4, '18:30 - 21:30', 'Tiệc nướng BBQ hải sản tươi sống dưới ánh lửa trại bập bùng, giao lưu văn nghệ acoustic bên sóng biển.', 4),
(5, 2, 1, '05:45 - 07:30', 'Đón bình minh rực rỡ trên biển Cần Giờ, đi bộ dạo rừng phi lao và thưởng thức bữa sáng nóng hổi.', 4),
(5, 2, 2, '08:30 - 11:00', 'Viếng Lăng Ông Thủy Tướng Cần Thạnh và tự do mua sắm đặc sản tại chợ hải sản Hàng Dương.', 5),
(5, 2, 3, '11:30 - 14:30', 'Dùng bữa trưa địa phương, thu dọn lều sạch rác bảo vệ môi trường biển và khởi hành về TP.HCM.', NULL),

-- Tour 6 (5 mốc - 1 Ngày)
(6, 1, 1, '07:00 - 07:30', 'Xuất phát từ TP.HCM, đoàn được trang bị nón lá, găng tay bảo hộ và phổ biến kiến thức bảo vệ rừng phòng hộ.', NULL),
(6, 1, 2, '09:00 - 11:30', 'Phối hợp cùng cán bộ kiểm lâm thực hành ươm bầu và trực tiếp trồng 50 cây đước non tại bãi bồi ven rừng.', 1),
(6, 1, 3, '11:45 - 13:15', 'Dùng bữa trưa thực đơn xanh bền vững sử dụng hộp lá chuối, hạn chế tối đa rác thải nhựa dùng một lần.', NULL),
(6, 1, 4, '13:30 - 15:30', 'Đi bộ trên cầu gỗ xuyên Rừng ngập mặn Cần Giờ, quan sát cá thòi lòi, cua biển và hệ thực vật ngập mặn.', 1),
(6, 1, 5, '15:45 - 17:30', 'Tổng kết chương trình, trao chứng nhận tình nguyện viên "Công dân Xanh Cần Giờ" và lên xe về lại TP.HCM.', NULL),

-- Tour 7 (5 mốc - 1 Ngày)
(7, 1, 1, '06:00 - 06:30', 'Xe du lịch đón đoàn đi Vũng Tàu theo tuyến cao tốc TP.HCM – Long Thành – Dầu Giây, dùng bữa sáng nhẹ.', NULL),
(7, 1, 2, '09:00 - 11:30', 'Chinh phục con đường uốn lượn lên Ngọn Hải Đăng Vũng Tàu cổ kính, thu trọn tầm mắt Bãi Trước & Bãi Sau.', 8),
(7, 1, 3, '11:45 - 13:15', 'Thưởng thức đặc sản trứ danh bánh khọt Vũng Tàu giòn rụm và lẩu cá đuối măng chua đậm vị biển.', NULL),
(7, 1, 4, '13:45 - 15:45', 'Tham quan Bạch Dinh (Villa Blanche) kiến trúc Pháp thế kỷ 19 giữa rừng hoa sứ cổ thụ trên triền Núi Lớn.', 9),
(7, 1, 5, '16:00 - 18:30', 'Dạo công viên Bãi Trước chụp ảnh hoàng hôn, dừng chân mua sữa tươi Long Thành trước khi về TP.HCM.', NULL),

-- Tour 8 (5 mốc - 1 Ngày)
(8, 1, 1, '06:30 - 07:00', 'Đón khách tại điểm hẹn TP.HCM, khởi hành theo cao tốc đến ga cáp treo chân Núi Lớn Vũng Tàu.', NULL),
(8, 1, 2, '09:00 - 11:30', 'Ngồi cabin cáp treo vượt biển ngắm toàn cảnh thành phố Vũng Tàu để lên Khu du lịch sinh thái Hồ Mây.', 10),
(8, 1, 3, '11:45 - 13:15', 'Thưởng thức bữa trưa tại nhà hàng trên đỉnh núi giữa không gian rừng thông mát lành quanh năm.', 10),
(8, 1, 4, '13:30 - 16:00', 'Khám phá vườn thú sinh thái, hồ nước nhân tạo, thác nước, đường trượt xe và khu vườn hoa ôn đới Hồ Mây.', 10),
(8, 1, 5, '16:15 - 18:30', 'Xuống cáp treo, ghé tiệm bánh bông lan trứng muối nổi tiếng mua quà và khởi hành về TP.HCM.', NULL),

-- Tour 9 (5 mốc - 1 Ngày)
(9, 1, 1, '05:30 - 06:00', 'Khởi hành sớm từ TP.HCM đi Vũng Tàu để tận hưởng không khí biển buổi sớm trong lành nhất.', NULL),
(9, 1, 2, '08:30 - 11:00', 'Check-in Cổng Trời Mũi Nghinh Phong và dạo bộ trên mũi đất vươn mình giữa hai bờ biển xanh biếc.', 6),
(9, 1, 3, '11:30 - 13:00', 'Ăn trưa gỏi cá mai đặc sản, cá bớp nướng muối ớt và hải sản tươi sống tại nhà hàng ven biển.', NULL),
(9, 1, 4, '13:30 - 15:45', 'Xuống bậc thang khám phá Bãi Vọng Nguyệt hoang sơ, tắm biển mát lạnh và chụp ảnh trên thềm đá tự nhiên.', 6),
(9, 1, 5, '16:00 - 18:30', 'Thưởng thức yaourt Cô Tiên mát lạnh, dạo Bãi Sau Vũng Tàu trước khi lên xe trở về TP.HCM.', NULL),

-- Tour 10 (7 mốc - 2 Ngày 1 Đêm)
(10, 1, 1, '06:30 - 07:00', 'Đón khách khởi hành đi TP. biển Vũng Tàu, dừng nghỉ dùng điểm tâm sáng đặc sản bánh canh Long Hương.', NULL),
(10, 1, 2, '09:30 - 12:00', 'Đến Vũng Tàu, gửi hành lý tại resort sinh thái Bãi Sau, tự do tắm biển sớm và ăn trưa hải sản.', NULL),
(10, 1, 3, '14:30 - 17:30', 'Chinh phục gần 1.000 bậc đá lên Tượng Chúa Kitô Vua trên đỉnh Núi Nhỏ, ngắm toàn cảnh biển Đông từ vai tượng.', 7),
(10, 1, 4, '18:30 - 21:00', 'Dùng bữa tối lẩu cá đuối & ốc biển, tự do đạp xe đôi dạo phố biển Thùy Vân và chợ đêm Vũng Tàu.', NULL),
(10, 2, 1, '06:30 - 08:30', 'Đón bình minh tại Mũi Nghinh Phong và nhâm nhi cà phê sáng ngắm sóng vỗ ven bờ đá.', 6),
(10, 2, 2, '09:00 - 11:30', 'Trải nghiệm lặn nông (snorkeling) ngắm san hô ven bãi đá và tắm biển tại Bãi Vọng Nguyệt.', 6),
(10, 2, 3, '12:00 - 16:30', 'Dùng bữa trưa hải sản, trả phòng, ghé mua khô mực & chả cá Vũng Tàu rồi về lại TP.HCM.', NULL),

-- Tour 11 (5 mốc - 1 Ngày)
(11, 1, 1, '06:00 - 06:30', 'Xe đón đoàn xuất phát đi Bà Rịa – Vũng Tàu, dừng ăn sáng và chuẩn bị trang bị gậy leo núi, nước điện giải.', NULL),
(11, 1, 2, '08:30 - 12:00', 'Khởi động kỹ và trekking 6km đường mòn rừng nguyên sinh Núi Dinh, chinh phục tảng đá lớn đỉnh La Bàn.', 10),
(11, 1, 3, '12:15 - 13:30', 'Thưởng thức bữa trưa dã ngoại đậm chất núi rừng với cơm lam, gà nướng muối ớt lá chanh bên dòng suối mát.', 10),
(11, 1, 4, '13:45 - 15:30', 'Nghỉ ngơi thư giãn, ngâm chân và tắm mát dưới thác nước Suối Tiên trong vắt giữa tán rừng già.', 10),
(11, 1, 5, '16:00 - 18:00', 'Trekking xuống chân núi, uống nước mía giải nhiệt và lên xe đưa đoàn về lại TP.HCM.', NULL),

-- Tour 12 (7 mốc - 2 Ngày 1 Đêm)
(12, 1, 1, '06:45 - 07:15', 'Đón khách tại trung tâm TP.HCM, qua phà Bình Khánh tiến về vùng sinh quyển xanh Cần Giờ.', NULL),
(12, 1, 2, '09:00 - 11:30', 'Đi ca nô cao tốc khám phá lõi Rừng ngập mặn Cần Giờ và quan sát khỉ hoang dã tự nhiên tại Đảo Khỉ.', 1),
(12, 1, 3, '11:45 - 13:30', 'Thưởng thức bữa trưa hải sản Cần Giờ tươi sống (ghẹ hấp, lẩu cá dứa) và nghỉ trưa thư giãn bên Bãi 30/4.', 4),
(12, 1, 4, '14:00 - 16:30', 'Lên phà biển Cần Giờ – Vũng Tàu vượt vịnh Gành Rái trong 30 phút ngắm cửa biển bao la, nhận phòng Bãi Trước.', 4),
(12, 1, 5, '18:30 - 21:00', 'Ăn tối bánh khọt Vũng Tàu & hải sản nướng, tự do tản bộ công viên Bãi Trước lộng gió.', NULL),
(12, 2, 1, '08:00 - 11:30', 'Tham quan Bạch Dinh hoa sứ trăm tuổi và chinh phục Ngọn Hải Đăng Vũng Tàu ngắm toàn thành phố biển.', 8),
(12, 2, 2, '12:00 - 16:30', 'Ăn trưa cơm niêu Vũng Tàu, trả phòng khách sạn, ghé Bò sữa Long Thành và về lại TP.HCM.', 9),

-- Tour 13 (5 mốc - 1 Ngày)
(13, 1, 1, '05:30 - 06:00', 'Xe đón đoàn di chuyển tới Bãi Trước Vũng Tàu, nhận xe đạp thể thao địa hình và mũ bảo hiểm chuẩn an toàn.', NULL),
(13, 1, 2, '07:30 - 10:30', 'Đạp xe dọc cung đường ven biển đẹp nhất Vũng Tàu (Hạ Long – Trần Phú – Mũi Nghinh Phong) dưới tán bàng xanh.', 6),
(13, 1, 3, '11:00 - 13:00', 'Thưởng thức bữa trưa thực đơn năng lượng lành mạnh (cá hấp, salad rau mầm, canh chua) và nước ép trái cây.', NULL),
(13, 1, 4, '13:30 - 15:30', 'Tiếp tục đạp xe dạo sườn Núi Lớn ghé Bạch Dinh và dừng chụp ảnh làng tàu cá Bãi Dâu yên bình.', 9),
(13, 1, 5, '16:00 - 18:30', 'Trả xe đạp thể thao, uống dừa tươi giải nhiệt bên bờ biển Bãi Trước và lên xe trở về TP.HCM.', NULL),

-- Tour 14 (5 mốc - 1 Ngày)
(14, 1, 1, '13:00 - 13:30', 'Xe đón khách buổi trưa tại trung tâm TP.HCM, khởi hành xuôi về vùng sông nước Cần Giờ.', NULL),
(14, 1, 2, '15:15 - 17:00', 'Lên thuyền gỗ mái lá dạo qua các luồng lạch yên bình trong Khu dự trữ sinh quyển Rừng ngập mặn Cần Giờ.', 1),
(14, 1, 3, '17:15 - 18:15', 'Thưởng ngoạn khoảnh khắc hoàng hôn nhuộm đỏ sông Lòng Tàu và tận hưởng làn gió sông mát rượi.', 1),
(14, 1, 4, '18:15 - 19:15', 'Dùng bữa tối nhẹ đậm chất miền sông nước (cháo hàu nóng, tôm đất hấp nước dừa) ngay trên thuyền.', 1),
(14, 1, 5, '19:15 - 20:30', 'Tắt đèn máy thuyền, lặng ngắm hàng nghìn ánh đom đóm lấp lánh trên tán cây bần đêm rồi về lại TP.HCM.', 1),

-- Tour 15 (7 mốc - 2 Ngày 1 Đêm)
(15, 1, 1, '07:00 - 07:30', 'Khởi hành từ TP.HCM đi về vùng nông nghiệp sinh thái xanh Bà Rịa – Vũng Tàu.', NULL),
(15, 1, 2, '09:30 - 12:00', 'Tham quan vườn bưởi da xanh và nông trại hữu cơ, trải nghiệm tự hái trái cây và pha nước ép tươi tại vườn.', 10),
(15, 1, 3, '12:15 - 14:30', 'Thưởng thức bữa trưa "farm-to-table" hoàn toàn từ rau sạch, gà vườn và nhận phòng bungalow gỗ giữa thiên nhiên.', NULL),
(15, 1, 4, '15:30 - 18:30', 'Ngâm mình tắm suối khoáng ấm phục hồi sức khỏe và thưởng trà thảo mộc ngắm chiều buông trên đồi xanh.', 10),
(15, 2, 1, '07:30 - 09:00', 'Dùng bữa sáng hữu cơ ngoài trời và tự tay thu hoạch giỏ rau quả sạch theo mùa.', NULL),
(15, 2, 2, '09:00 - 12:00', 'Di chuyển đi cáp treo lên đỉnh Núi Lớn tham quan rừng hoa rực rỡ và hồ nước trên mây tại Hồ Mây.', 10),
(15, 2, 3, '12:15 - 16:00', 'Dùng cơm trưa trên núi, đóng gói giỏ nông sản làm quà và khởi hành về TP.HCM.', NULL),

-- Tour 16 (6 mốc - 1 Ngày)
(16, 1, 1, '06:45 - 07:15', 'Đón khách tại Bến Bạch Đằng (Quận 1), lên tàu cao tốc sinh thái ngắm cảnh sông Sài Gòn tiến về Cần Giờ.', 1),
(16, 1, 2, '08:30 - 10:30', 'Cập bến Cần Giờ, tham quan Khu bảo tồn Đảo Khỉ hoang dã và dạo cầu gỗ khám phá hệ sinh thái rừng đước.', 2),
(16, 1, 3, '10:45 - 12:30', 'Vượt vịnh Gành Rái bằng phà biển sang Vũng Tàu, dùng bữa trưa hải sản phố biển (lẩu cá đuối, mực nướng).', 4),
(16, 1, 4, '13:30 - 15:30', 'Đón gió biển tại Mũi Nghinh Phong – Cổng Trời Vũng Tàu, chụp ảnh triền đá và tắm biển Bãi Vọng Nguyệt.', 6),
(16, 1, 5, '15:45 - 16:45', 'Thưởng thức yaourt Cô Tiên, ngắm cảnh Bãi Sau – Bãi Trước trước khi rời phố biển.', 6),
(16, 1, 6, '17:00 - 19:00', 'Khởi hành trở về TP.HCM (tàu cao tốc hoặc xe du lịch đón trả tận điểm hẹn trung tâm).', NULL),

-- Tour 17 (8 mốc - 2 Ngày 1 Đêm)
(17, 1, 1, '06:45 - 07:15', 'Tập trung tại Nhà Văn hóa Thanh Niên (Quận 1), khởi hành hướng về Khu dự trữ sinh quyển Cần Giờ.', 3),
(17, 1, 2, '09:00 - 11:30', 'Đi cano len lỏi rạch đước vào tham quan Di tích Chiến khu Rừng Sác, nghe thuyết minh lịch sử Đặc công Rừng Sác.', 3),
(17, 1, 3, '11:45 - 13:30', 'Thưởng thức bữa trưa lẩu cá dứa Cần Giờ & hải sản tươi sống, nghỉ trưa đón gió biển tại Bãi biển 30/4.', 4),
(17, 1, 4, '14:00 - 16:45', 'Trải nghiệm phà biển Cần Giờ – Vũng Tàu ngắm vịnh Gành Rái, sang TP. biển Vũng Tàu nhận phòng nghỉ ngơi.', 4),
(17, 1, 5, '18:30 - 21:00', 'Ăn tối bánh khọt & hải sản nướng Vũng Tàu, tự do tản bộ quảng trường biển Bãi Sau về đêm.', NULL),
(17, 2, 1, '07:30 - 11:00', 'Chinh phục đỉnh Núi Nhỏ chiêm bái Tượng Chúa Kitô Vua và ngắm toàn cảnh bán đảo Vũng Tàu xanh biếc.', 7),
(17, 2, 2, '11:30 - 13:15', 'Dùng bữa trưa cơm niêu đặc sản Vũng Tàu, trả phòng khách sạn và di chuyển sang ga cáp treo Núi Lớn.', 10),
(17, 2, 3, '13:30 - 17:30', 'Đi cáp treo tham quan rừng thông, vườn thú & hồ nước trên đỉnh Hồ Mây trước khi lên xe về lại TP.HCM.', 10);

-- =============================================================================
-- 6. NẠP DỊCH VỤ DU LỊCH KÈM THEO
-- =============================================================================
INSERT INTO dich_vu_kem (id, ten, gia, don_vi) VALUES
(1, 'Chèo thuyền SUP thể thao xuyên rừng ngập mặn', 150000, 'người'),
(2, 'Tiệc nướng BBQ hải sản Cần Giờ tươi sống', 250000, 'suất'),
(3, 'Thuê lều cắm trại sinh thái cao cấp kèm đệm', 200000, 'lều'),
(4, 'Bảo hiểm du lịch mạo hiểm & sinh thái toàn diện', 50000, 'người'),
(5, 'Xe đạp thể thao khám phá bờ biển & làng chài', 80000, 'xe'),
(6, 'Vé cáp treo & vui chơi Khu sinh thái Hồ Mây', 350000, 'người'),
(7, 'Gói chụp ảnh kỷ niệm & flycam sinh thái theo đoàn', 300000, 'đoàn'),
(8, 'Nâng hạng ghế VIP tàu cao tốc & nước uống điện giải', 120000, 'người');

SELECT setval('dich_vu_kem_id_seq', 8);

-- =============================================================================
-- 7. NẠP CHÍNH SÁCH HỦY ĐẶT CHỖ
-- =============================================================================
INSERT INTO chinh_sach_huy (id, so_gio_truoc, phan_tram_hoan) VALUES
(1, 72, 100), -- Hủy trước 72 giờ: Hoàn 100%
(2, 48, 70),  -- Hủy trước 48 giờ: Hoàn 70%
(3, 24, 50),  -- Hủy trước 24 giờ: Hoàn 50%
(4, 0, 0);    -- Hủy dưới 24 giờ: Hoàn 0%

SELECT setval('chinh_sach_huy_id_seq', 4);

-- =============================================================================
-- 8. NẠP ĐỦ 64 SUẤT KHỞI HÀNH (Tour 1-15: 60 suất, Tour 16-17: 4 suất)
-- =============================================================================
INSERT INTO suat_khoi_hanh (id, tour_id, ngay_di, gio_tap_trung, diem_tap_trung, phuong_tien, so_cho, hdv_id, trang_thai)
SELECT
    s_id,
    ((s_id - 1) % 15) + 1 AS tour_id,
    (CURRENT_DATE + ((s_id - 1) * 2)::INT) AS ngay_di,
    CASE (s_id % 3)
        WHEN 0 THEN '06:00'
        WHEN 1 THEN '07:00'
        ELSE '07:30'
    END AS gio_tap_trung,
    CASE ((s_id - 1) % 15) + 1
        WHEN 1 THEN 'Bến xe Miền Tây - Cổng số 2'
        WHEN 7 THEN 'Nhà Văn hóa Thanh Niên - 04 Phạm Ngọc Thạch'
        WHEN 12 THEN 'Bến phà Cần Giờ - Tắc Xuất'
        ELSE 'Bến xe Miền Đông mới - Quận 9'
    END AS diem_tap_trung,
    CASE (s_id % 2)
        WHEN 0 THEN 'Xe du lịch Hyundai Universe 45 chỗ đời mới'
        ELSE 'Xe Ford Transit du lịch sinh thái 16 chỗ'
    END AS phuong_tien,
    30 AS so_cho,
    ((s_id - 1) % 8) + 1 AS hdv_id,
    'MO_BAN' AS trang_thai
FROM generate_series(1, 60) AS s_id;

INSERT INTO suat_khoi_hanh (id, tour_id, ngay_di, gio_tap_trung, diem_tap_trung, phuong_tien, so_cho, hdv_id, trang_thai) VALUES
(61, 16, '2026-12-20', '06:30', 'Bến Bạch Đằng - Quận 1, TP.HCM', 'Tàu cao tốc sinh thái & Xe du lịch 29 chỗ', 28, 1, 'MO_BAN'),
(62, 16, '2026-12-27', '06:30', 'Bến Bạch Đằng - Quận 1, TP.HCM', 'Tàu cao tốc sinh thái & Xe du lịch 29 chỗ', 28, 2, 'MO_BAN'),
(63, 17, '2026-12-26', '06:30', 'Nhà Văn hóa Thanh Niên - 04 Phạm Ngọc Thạch, Q1', 'Xe du lịch Hyundai Universe 45 chỗ & Phà biển', 30, 3, 'MO_BAN'),
(64, 17, '2027-01-03', '06:30', 'Nhà Văn hóa Thanh Niên - 04 Phạm Ngọc Thạch, Q1', 'Xe du lịch Hyundai Universe 45 chỗ & Phà biển', 30, 4, 'MO_BAN');

SELECT setval('suat_khoi_hanh_id_seq', 64);

-- =============================================================================
-- 9. NẠP ĐỦ 200 ĐƠN ĐẶT CHỖ KÈM HÀNH KHÁCH, DỊCH VỤ KÈM, ĐÁNH GIÁ, ĐIỂM DANH
-- =============================================================================
DO $$
DECLARE
    i INT;
    v_suat_id INT;
    v_khach_id INT;
    v_tour_id INT;
    v_gia_nl NUMERIC(12,2);
    v_gia_te NUMERIC(12,2);
    v_so_nl INT;
    v_so_te INT;
    v_tong_tien NUMERIC(12,2);
    v_dat_cho_id INT;
    v_ma_ve VARCHAR(50);
    v_trang_thai VARCHAR(50);
    v_hdv_uid INT;
    v_hk_id INT;
BEGIN
    FOR i IN 1..200 LOOP
        -- Phân bổ suất khởi hành từ 1 đến 60
        v_suat_id := ((i - 1) % 60) + 1;
        -- Phân bổ khách hàng (khach1, khach2, khach3..khach10)
        v_khach_id := ((i - 1) % 10) + 3; -- ID người dùng 3 đến 12
        IF i = 1 THEN v_khach_id := 3; END IF; -- khach1@gmail.com
        IF i = 2 THEN v_khach_id := 4; END IF; -- khach2@gmail.com

        -- Lấy giá tour tương ứng
        SELECT t.id, t.gia_nguoi_lon, t.gia_tre_em
        INTO v_tour_id, v_gia_nl, v_gia_te
        FROM suat_khoi_hanh s
        JOIN tour t ON s.tour_id = t.id
        WHERE s.id = v_suat_id;

        -- Số lượng khách đi kèm
        v_so_nl := (i % 2) + 1; -- 1 hoặc 2 người lớn
        v_so_te := CASE WHEN i % 3 = 0 THEN 1 ELSE 0 END; -- thỉnh thoảng có 1 trẻ em

        v_tong_tien := (v_so_nl * v_gia_nl) + (v_so_te * v_gia_te);

        -- Mã vé định dạng chuẩn
        v_ma_ve := 'ECO-202611-' || LPAD(i::TEXT, 4, '0');

        -- Trạng thái đơn đặt (phân bổ đều DA_HUY và DA_CHECKIN qua toàn bộ các tour)
        IF i % 14 = 0 THEN
            v_trang_thai := 'DA_HUY';
        ELSIF i % 3 = 0 OR i % 4 = 0 THEN
            v_trang_thai := 'DA_CHECKIN';
        ELSE
            v_trang_thai := 'DA_DAT';
        END IF;

        -- Chèn đơn đặt chỗ
        INSERT INTO dat_cho (id, suat_id, khach_id, so_nguoi_lon, so_tre_em, tong_tien, tien_hoan, ma_ve, trang_thai, dat_luc)
        VALUES (
            i,
            v_suat_id,
            v_khach_id,
            v_so_nl,
            v_so_te,
            v_tong_tien,
            CASE WHEN v_trang_thai = 'DA_HUY' THEN v_tong_tien * 0.7 ELSE 0 END,
            v_ma_ve,
            v_trang_thai,
            NOW() - ((200 - i) || ' hours')::INTERVAL
        ) RETURNING id INTO v_dat_cho_id;

        -- Chèn danh sách hành khách cho đơn đặt
        INSERT INTO hanh_khach (dat_cho_id, ho_ten, nam_sinh, cccd, loai_ve)
        VALUES (v_dat_cho_id, 'Hành Khách ' || i || 'A', 1990 + (i % 15), '079' || LPAD((100000000 + i)::TEXT, 9, '0'), 'NGUOI_LON')
        RETURNING id INTO v_hk_id;

        IF v_so_nl > 1 THEN
            INSERT INTO hanh_khach (dat_cho_id, ho_ten, nam_sinh, cccd, loai_ve)
            VALUES (v_dat_cho_id, 'Hành Khách ' || i || 'B', 1992 + (i % 12), '079' || LPAD((200000000 + i)::TEXT, 9, '0'), 'NGUOI_LON');
        END IF;

        IF v_so_te > 0 THEN
            INSERT INTO hanh_khach (dat_cho_id, ho_ten, nam_sinh, cccd, loai_ve)
            VALUES (v_dat_cho_id, 'Trẻ Em ' || i || 'C', 2018 + (i % 5), NULL, 'TRE_EM');
        END IF;

        -- Chèn dịch vụ đi kèm nếu có (khoảng 50% đơn đặt kèm dịch vụ sinh thái)
        IF i % 2 = 0 THEN
            INSERT INTO dat_dich_vu (dat_cho_id, dich_vu_id, so_luong)
            VALUES (v_dat_cho_id, ((i % 5) + 1), v_so_nl)
            ON CONFLICT DO NOTHING;
        END IF;

        -- Nếu đơn đặt đã check-in, lưu thông tin điểm danh và đánh giá
        IF v_trang_thai = 'DA_CHECKIN' THEN
            -- Điểm danh bởi điều hành viên
            INSERT INTO diem_danh_tour (dat_cho_id, hanh_khach_id, thoi_diem, nguoi_quet_id)
            VALUES (v_dat_cho_id, v_hk_id, NOW() - ((200 - i) || ' hours')::INTERVAL, 2);

            -- Thêm đánh giá chất lượng (4 sao hoặc 5 sao, không chèn ảnh mẫu)
            INSERT INTO danh_gia (dat_cho_id, so_sao_tour, so_sao_hdv, noi_dung, anh_url, tao_luc)
            VALUES (
                v_dat_cho_id,
                CASE WHEN i % 5 = 0 THEN 4 ELSE 5 END,
                5,
                CASE (i % 5)
                    WHEN 0 THEN 'Lịch trình hợp lý, HDV thuyết minh rất có tâm về hệ sinh thái rừng ngập mặn và biển Vũng Tàu.'
                    WHEN 1 THEN 'Phong cảnh xanh mát, ẩm thực hải sản tươi ngon đúng chuẩn địa phương, rất đáng trải nghiệm cuối tuần!'
                    WHEN 2 THEN 'Tổ chức chuyên nghiệp, xe đưa đón và tàu/phà đúng giờ, gia đình mình ai cũng hài lòng.'
                    WHEN 3 THEN 'Không khí trong lành, nhiều điểm check-in đẹp và các hoạt động bảo vệ thiên nhiên rất ý nghĩa.'
                    ELSE 'Tour sinh thái chất lượng cao, HDV nhiệt tình hỗ trợ cả người lớn tuổi và trẻ nhỏ trong đoàn.'
                END,
                NULL,
                NOW() - ((100 - (i / 2)) || ' hours')::INTERVAL
            )
            ON CONFLICT (dat_cho_id) DO NOTHING;
        END IF;

    END LOOP;
END $$;

SELECT setval('dat_cho_id_seq', 200);
SELECT setval('hanh_khach_id_seq', (SELECT MAX(id) FROM hanh_khach));
SELECT setval('dat_dich_vu_id_seq', (SELECT MAX(id) FROM dat_dich_vu));
SELECT setval('diem_danh_tour_id_seq', (SELECT COALESCE(MAX(id), 1) FROM diem_danh_tour));
SELECT setval('danh_gia_id_seq', (SELECT COALESCE(MAX(id), 1) FROM danh_gia));

-- =============================================================================
-- Dữ liệu mẫu mã khuyến mãi đặt tour sinh thái
-- =============================================================================
INSERT INTO khuyen_mai (
    ma, tieu_de, mo_ta, loai_giam, gia_tri, giam_toi_da,
    don_toi_thieu, so_khach_toi_thieu, gioi_han_luot, trang_thai
) VALUES
    ('ECOTOUR10', 'Giảm 10% tối đa 150.000đ', 'Ưu đãi dành cho mọi tour sinh thái Cần Giờ - Vũng Tàu', 'PHAN_TRAM', 10, 150000, 0, 1, 200, 'HOAT_DONG'),
    ('XANH50', 'Giảm ngay 50.000đ', 'Áp dụng cho đơn đặt chỗ từ 400.000đ trở lên', 'CO_DINH', 50000, NULL, 400000, 1, 150, 'HOAT_DONG'),
    ('NHOM4', 'Ưu đãi nhóm 100.000đ', 'Áp dụng cho đoàn đi từ 4 hành khách trở lên', 'CO_DINH', 100000, NULL, 0, 4, 100, 'HOAT_DONG'),
    ('LIENTUYEN100', 'Giảm 120.000đ tour Liên tuyến', 'Áp dụng cho đơn đặt từ 1.200.000đ trở lên', 'CO_DINH', 120000, NULL, 1200000, 1, 80, 'HOAT_DONG')
ON CONFLICT (ma) DO NOTHING;
