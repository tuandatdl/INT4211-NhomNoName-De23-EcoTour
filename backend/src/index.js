const express = require('express');
const cors = require('cors');
require('dotenv').config();

const { truyVan } = require('./db');
const { xacThuc, choPhep } = require('./middleware/auth');
const authRoutes = require('./routes/auth.routes');
const datChoRoutes = require('./routes/datCho.routes');
const { xuLyDiemDanhTour, damBaoCauTrucHanhKhach } = require('./routes/datCho.routes');
const baoCaoRoutes = require('./routes/baoCao.routes');
const tourRoutes = require('./routes/tour.routes');
const danhMucRoutes = require('./routes/danhMuc.routes');
const khuyenMaiRoutes = require('./routes/khuyenMai.routes');
const hinhAnhRoutes = require('./routes/hinhAnh.routes');
const thongBaoRoutes = require('./routes/thongBao.routes');
const { kiemTraDieuKienDanhGia, damBaoCauTrucKhuyenMai } = require('./utils/nghiepVu');

const app = express();
const PORT = process.env.PORT || 3000;

app.set('trust proxy', 1);
app.use(cors());
app.use(express.json({ limit: '6mb' }));

// =============================================================================
// 1. TRANG CHỦ & HEALTH CHECK ENDPOINT
// =============================================================================
app.get('/', (req, res) => {
  res.status(200).json({
    thanhCong: true,
    duAn: 'Hệ thống Đặt Tour Du Lịch Sinh Thái Cần Giờ – Vũng Tàu',
    deTai: 23,
    hocPhan: 'INT4211',
    nhom: 'NhomNoName',
    endpointsCongKhai: [
      '/health',
      '/tour',
      '/tour/1',
      '/tour/1/lich-trinh',
      '/tour/1/suat',
      '/diem-den',
      '/huong-dan-vien',
      '/danh-muc/diem-den',
      '/danh-muc/hdv',
      '/danh-muc/dich-vu-kem',
      '/khuyen-mai'
    ],
    thoiGian: new Date().toISOString()
  });
});

app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    nhom: 'NhomNoName',
    deTai: 23,
    hocPhan: 'INT4211',
    thoiGian: new Date().toISOString()
  });
});

// =============================================================================
// 2. GẮN CÁC MODULE NGHIỆP VỤ CỦA TV1 (ĐỖ LÊ TUẤN ĐẠT - NHÓM TRƯỞNG)
// =============================================================================
app.use('/auth', authRoutes);
app.use('/dat-cho', datChoRoutes);
app.use('/bao-cao', baoCaoRoutes);
app.use('/khuyen-mai', khuyenMaiRoutes);
app.use('/hinh-anh', hinhAnhRoutes);
app.use('/thong-bao', thongBaoRoutes);

// Endpoint POST /diem-danh-tour theo đúng bảng đặc tả API đề bài
app.post('/diem-danh-tour', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), xuLyDiemDanhTour);

// =============================================================================
// 3. GẮN CÁC MODULE QUẢN LÝ CỦA TV2 (NGUYỄN NHẬT DUY)
// Khớp 100% với ApiService.java trên Android Admin
// =============================================================================
// Quản trị Tour & Suất khởi hành
app.use('/quan-ly/tour', tourRoutes);
app.use('/quan-ly/tours', tourRoutes);

// Hỗ trợ alias trực tiếp nếu gọi /quan-ly/suat/:id không kèm prefix /tour
app.use('/quan-ly/suat', (req, res, next) => {
  req.url = '/suat' + req.url;
  tourRoutes(req, res, next);
});

// Danh mục Hướng dẫn viên, Điểm đến, Dịch vụ kèm
app.use('/danh-muc', danhMucRoutes);
app.use('/huong-dan-vien', (req, res, next) => {
  req.url = '/hdv' + (req.url === '/' ? '' : req.url);
  danhMucRoutes(req, res, next);
});
app.use('/', danhMucRoutes); // Hỗ trợ gọi tắt trực tiếp: /hdv, /diem-den, /dich-vu-kem

// =============================================================================
// 4. API CÔNG KHAI DÀNH CHO KHÁCH DU LỊCH & CLIENT MOBILE (FLUTTER)
// Duyệt danh sách tour, xem chi tiết, xem lịch trình và suất khởi hành
// =============================================================================

// GET /tour - Danh sách tour hoạt động kèm đánh giá sao trung bình và bộ lọc
app.get('/tour', async (req, res) => {
  try {
    const { khu_vuc, diem_den, so_ngay, gia_max, tu_khoa } = req.query;
    let sql = `
      SELECT t.id, t.ten, t.mo_ta, t.so_ngay, t.gia_nguoi_lon, t.gia_tre_em, t.anh_url, t.trang_thai,
             COALESCE(ROUND(AVG(dg.so_sao_tour), 1), 5.0) AS danh_gia_sao,
             COUNT(DISTINCT dg.id)::int AS so_luot_danh_gia
      FROM tour t
      LEFT JOIN suat_khoi_hanh s ON t.id = s.tour_id
      LEFT JOIN dat_cho dc ON s.id = dc.suat_id
        AND (dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT') OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')))
      LEFT JOIN danh_gia dg ON dc.id = dg.dat_cho_id
      WHERE t.trang_thai = 'HOAT_DONG'
    `;
    const params = [];

    const diaDiemLoc = diem_den || khu_vuc;
    if (diaDiemLoc) {
      params.push(`%${String(diaDiemLoc).trim()}%`);
      sql += ` AND (t.ten ILIKE $${params.length} OR t.mo_ta ILIKE $${params.length} OR EXISTS (
        SELECT 1 FROM lich_trinh lt
        JOIN diem_den dd ON lt.diem_den_id = dd.id
        WHERE lt.tour_id = t.id AND (dd.khu_vuc ILIKE $${params.length} OR dd.ten ILIKE $${params.length})
      ))`;
    }
    if (so_ngay) {
      params.push(parseInt(so_ngay, 10));
      sql += ` AND t.so_ngay = $${params.length}`;
    }
    if (gia_max) {
      params.push(parseFloat(gia_max));
      sql += ` AND t.gia_nguoi_lon <= $${params.length}`;
    }
    if (tu_khoa) {
      params.push(`%${String(tu_khoa).trim()}%`);
      sql += ` AND (t.ten ILIKE $${params.length} OR t.mo_ta ILIKE $${params.length})`;
    }

    sql += ` GROUP BY t.id ORDER BY t.id ASC`;
    const r = await truyVan(sql, params);
    return res.status(200).json(r.rows);
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy danh sách tour' });
  }
});

// GET /tour/:id - Chi tiết 1 tour công khai
app.get('/tour/:id', async (req, res) => {
  try {
    const tourId = parseInt(req.params.id, 10);
    if (!Number.isInteger(tourId) || tourId <= 0 || String(tourId) !== String(req.params.id).trim()) {
      return res.status(400).json({ loi: 'Mã tour không hợp lệ' });
    }
    const sql = `
      SELECT t.id, t.ten, t.mo_ta, t.so_ngay, t.gia_nguoi_lon, t.gia_tre_em, t.anh_url, t.trang_thai,
             COALESCE(ROUND(AVG(dg.so_sao_tour), 1), 5.0) AS danh_gia_sao,
             COUNT(DISTINCT dg.id)::int AS so_luot_danh_gia
      FROM tour t
      LEFT JOIN suat_khoi_hanh s ON t.id = s.tour_id
      LEFT JOIN dat_cho dc ON s.id = dc.suat_id
        AND (dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT') OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')))
      LEFT JOIN danh_gia dg ON dc.id = dg.dat_cho_id
      WHERE t.id = $1
      GROUP BY t.id
    `;
    const r = await truyVan(sql, [tourId]);
    if (r.rowCount === 0) {
      return res.status(404).json({ loi: 'Không tìm thấy tour du lịch' });
    }

    const tourRow = r.rows[0];
    const [ddRes, suatInfoRes] = await Promise.all([
      truyVan(
        `SELECT DISTINCT dd.id, dd.ten, dd.khu_vuc, dd.mo_ta, dd.anh_url
         FROM lich_trinh lt
         JOIN diem_den dd ON lt.diem_den_id = dd.id
         WHERE lt.tour_id = $1
         ORDER BY dd.id ASC`,
        [tourId]
      ),
      truyVan(
        `SELECT
           COALESCE(ARRAY_AGG(DISTINCT phuong_tien) FILTER (WHERE phuong_tien IS NOT NULL), '{}') AS cac_phuong_tien,
           COALESCE(ARRAY_AGG(DISTINCT diem_tap_trung) FILTER (WHERE diem_tap_trung IS NOT NULL), '{}') AS cac_diem_don
         FROM suat_khoi_hanh
         WHERE tour_id = $1 AND trang_thai != 'DA_HUY'`,
        [tourId]
      )
    ]);

    return res.status(200).json({
      ...tourRow,
      diem_tham_quan: ddRes.rows,
      cac_phuong_tien: suatInfoRes.rows[0]?.cac_phuong_tien || [],
      cac_diem_don: suatInfoRes.rows[0]?.cac_diem_don || []
    });
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy chi tiết tour' });
  }
});

// GET /tour/:id/danh-gia - Danh sách đánh giá của khách hàng đã đi tour
app.get('/tour/:id/danh-gia', async (req, res) => {
  try {
    const tourId = parseInt(req.params.id, 10);
    if (!Number.isInteger(tourId) || tourId <= 0 || String(tourId) !== String(req.params.id).trim()) {
      return res.status(400).json({ loi: 'Mã tour không hợp lệ' });
    }
    const sql = `
      SELECT dg.id,
             dg.dat_cho_id,
             dg.so_sao_tour,
             dg.so_sao_hdv,
             dg.noi_dung,
             dg.anh_url,
             dg.tao_luc,
             nd.ho_ten AS ten_khach,
             s.ngay_di,
             hdv.ho_ten AS ten_hdv
      FROM danh_gia dg
      JOIN dat_cho dc ON dg.dat_cho_id = dc.id
      JOIN suat_khoi_hanh s ON dc.suat_id = s.id
      JOIN nguoi_dung nd ON dc.khach_id = nd.id
      LEFT JOIN huong_dan_vien hdv ON s.hdv_id = hdv.id
      WHERE s.tour_id = $1
        AND (dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT') OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')))
      ORDER BY dg.tao_luc DESC, dg.id DESC
    `;
    const r = await truyVan(sql, [tourId]);
    const ds = r.rows;
    const tongLuot = ds.length;
    const tongSaoTour = ds.reduce((acc, item) => acc + Number(item.so_sao_tour || 0), 0);
    const tongSaoHdv = ds.reduce((acc, item) => acc + Number(item.so_sao_hdv || 0), 0);
    const phanBoSao = { '5': 0, '4': 0, '3': 0, '2': 0, '1': 0 };
    for (const item of ds) {
      const k = String(item.so_sao_tour || 5);
      if (phanBoSao[k] !== undefined) phanBoSao[k] += 1;
    }

    return res.status(200).json({
      thanhCong: true,
      tour_id: tourId,
      thongKe: {
        tongLuot,
        diemTrungBinhTour: tongLuot > 0 ? Number((tongSaoTour / tongLuot).toFixed(1)) : 5.0,
        diemTrungBinhHdv: tongLuot > 0 ? Number((tongSaoHdv / tongLuot).toFixed(1)) : 5.0,
        phanBoSao
      },
      duLieu: ds
    });
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy đánh giá tour' });
  }
});

// GET /tour/:id/lich-trinh - Lịch trình chi tiết của tour theo thứ tự ngày và giờ
app.get('/tour/:id/lich-trinh', async (req, res) => {
  try {
    const tourId = parseInt(req.params.id, 10);
    if (!Number.isInteger(tourId) || tourId <= 0 || String(tourId) !== String(req.params.id).trim()) {
      return res.status(400).json({ loi: 'Mã tour không hợp lệ' });
    }
    const sql = `
      SELECT lt.id, lt.tour_id, lt.ngay_thu, lt.thu_tu, lt.gio, lt.hoat_dong, lt.diem_den_id,
             dd.ten AS ten_diem_den, dd.khu_vuc AS khu_vuc_diem_den,
             dd.vi_do, dd.kinh_do, dd.anh_url AS anh_diem_den
      FROM lich_trinh lt
      LEFT JOIN diem_den dd ON lt.diem_den_id = dd.id
      WHERE lt.tour_id = $1
      ORDER BY lt.ngay_thu ASC, lt.thu_tu ASC
    `;
    const r = await truyVan(sql, [tourId]);
    return res.status(200).json(r.rows);
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy lịch trình tour' });
  }
});

// GET /tour/:id/suat - Danh sách suất khởi hành kèm tính toán so_cho_con_lai
app.get('/tour/:id/suat', async (req, res) => {
  try {
    const tourId = parseInt(req.params.id, 10);
    if (!Number.isInteger(tourId) || tourId <= 0 || String(tourId) !== String(req.params.id).trim()) {
      return res.status(400).json({ loi: 'Mã tour không hợp lệ' });
    }
    const sql = `
      SELECT s.id, s.tour_id, s.ngay_di, s.gio_tap_trung, s.diem_tap_trung,
             s.phuong_tien, s.so_cho, s.hdv_id,
             h.ho_ten AS ten_hdv, h.sdt AS sdt_hdv, s.trang_thai,
             COALESCE(SUM(CASE WHEN dc.trang_thai != 'DA_HUY' THEN (dc.so_nguoi_lon + dc.so_tre_em) ELSE 0 END), 0)::int AS so_cho_da_dat,
             (s.so_cho - COALESCE(SUM(CASE WHEN dc.trang_thai != 'DA_HUY' THEN (dc.so_nguoi_lon + dc.so_tre_em) ELSE 0 END), 0))::int AS so_cho_con_lai
      FROM suat_khoi_hanh s
      LEFT JOIN huong_dan_vien h ON s.hdv_id = h.id
      LEFT JOIN dat_cho dc ON s.id = dc.suat_id
      WHERE s.tour_id = $1
      GROUP BY s.id, h.ho_ten, h.sdt
      ORDER BY s.ngay_di ASC, s.gio_tap_trung ASC
    `;
    const r = await truyVan(sql, [tourId]);
    return res.status(200).json(r.rows);
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy danh sách suất khởi hành' });
  }
});

// POST /danh-gia - Gửi đánh giá sao cho tour và hướng dẫn viên
// Chỉ cho phép sau khi chuyến đi đã hoàn tất (HOAN_TAT) và khách đã tham gia (check-in)
app.post('/danh-gia', xacThuc, async (req, res) => {
  const { datChoId, soSaoTour, soSaoHdv, diemTour, diemHdv, noiDung, nhanXet, anhUrl } = req.body;
  const saoTour = Number(soSaoTour ?? diemTour);
  const saoHdv = Number(soSaoHdv ?? diemHdv ?? saoTour);
  const ghiChu = typeof (noiDung ?? nhanXet) === 'string' ? (noiDung ?? nhanXet).trim() : null;

  if (!datChoId || !Number.isInteger(saoTour) || !Number.isInteger(saoHdv) || saoTour < 1 || saoTour > 5 || saoHdv < 1 || saoHdv > 5) {
    return res.status(400).json({ loi: 'Vui lòng cung cấp đầy đủ datChoId và số sao từ 1 đến 5' });
  }
  if (ghiChu && ghiChu.length > 2000) {
    return res.status(400).json({ loi: 'Nội dung đánh giá không được vượt quá 2000 ký tự' });
  }

  try {
    const donRes = await truyVan(
      `SELECT dc.id, dc.khach_id, dc.trang_thai, s.trang_thai AS trang_thai_suat,
              EXISTS (SELECT 1 FROM danh_gia dg WHERE dg.dat_cho_id = dc.id) AS da_danh_gia
       FROM dat_cho dc
       JOIN suat_khoi_hanh s ON s.id = dc.suat_id
       WHERE dc.id = $1`,
      [datChoId]
    );
    const don = donRes.rows[0];
    const check = kiemTraDieuKienDanhGia(don, req.nguoiDung.id, {
      daDanhGia: Boolean(don && don.da_danh_gia)
    });
    if (!check.hopLe) {
      return res.status(check.status).json({ loi: check.loi });
    }

    const r = await truyVan(
      `INSERT INTO danh_gia (dat_cho_id, so_sao_tour, so_sao_hdv, noi_dung, anh_url, tao_luc)
       VALUES ($1, $2, $3, $4, $5, NOW())
       RETURNING *`,
      [datChoId, saoTour, saoHdv, ghiChu, anhUrl || null]
    );
    return res.status(201).json(r.rows[0]);
  } catch (e) {
    if (e.code === '23505') {
      return res.status(409).json({ loi: 'Đơn đặt chỗ này đã được đánh giá trước đó' });
    }
    return res.status(500).json({ loi: 'Lỗi máy chủ khi gửi đánh giá' });
  }
});

// =============================================================================
// 5. KHỞI CHẠY MÁY CHỦ
// =============================================================================
if (process.env.NODE_ENV !== 'test') {
  Promise.all([damBaoCauTrucKhuyenMai(), damBaoCauTrucHanhKhach()])
    .then(() => console.log('[ECOTOUR-BACKEND] Đã đồng bộ cấu trúc bảng khuyen_mai và hanh_khach'))
    .catch((err) => console.error('[ECOTOUR-BACKEND] Lỗi khởi tạo cấu trúc CSDL bổ sung:', err.message));

  app.listen(PORT, () => {
    console.log(`[ECOTOUR-BACKEND] Server đang chạy tại cổng http://localhost:${PORT}`);
    console.log(`[ECOTOUR-BACKEND] Endpoint kiểm tra: http://localhost:${PORT}/health`);
  });
}

module.exports = app;
