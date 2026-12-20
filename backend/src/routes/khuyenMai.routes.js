/**
 * =============================================================================
 * INT4211 - Nhóm NoName - Đề 23 - EcoTour
 * File: routes/khuyenMai.routes.js
 * Mô tả: API Quản lý Khuyến mãi (Admin Android + Kiểm tra/Lấy danh sách cho Flutter)
 * =============================================================================
 */

const express = require('express');
const router = express.Router();
const { truyVan } = require('../db');
const { xacThuc, choPhep } = require('../middleware/auth');

router.param('id', (req, res, next, val) => {
  const num = parseInt(val, 10);
  if (!Number.isInteger(num) || num <= 0 || String(num) !== String(val).trim()) {
    return res.status(400).json({
      thanhCong: false,
      loi: 'Mã khuyến mãi (ID) không hợp lệ',
      thongBao: 'Mã khuyến mãi (ID) không hợp lệ'
    });
  }
  next();
});
const {
  chuanHoaMaKhuyenMai,
  tinhGiamGiaTuKhuyenMai,
  kiemTraCapNhatKhuyenMaiDaDung,
  damBaoCauTrucKhuyenMai
} = require('../utils/nghiepVu');

function docDuLieuKhuyenMai(body) {
  const ma = chuanHoaMaKhuyenMai(body.ma);
  const tieuDe = typeof body.tieu_de === 'string' ? body.tieu_de.trim() : '';
  const moTa = typeof body.mo_ta === 'string' && body.mo_ta.trim() ? body.mo_ta.trim() : null;
  const loaiGiam = body.loai_giam === 'PHAN_TRAM' ? 'PHAN_TRAM' : 'CO_DINH';
  const giaTri = Number(body.gia_tri);
  const giamToiDa =
    body.giam_toi_da === null || body.giam_toi_da === '' || body.giam_toi_da === undefined
      ? null
      : Number(body.giam_toi_da);
  const donToiThieu =
    body.don_toi_thieu === null || body.don_toi_thieu === '' || body.don_toi_thieu === undefined
      ? 0
      : Number(body.don_toi_thieu);
  const soKhachToiThieu =
    body.so_khach_toi_thieu === null ||
    body.so_khach_toi_thieu === '' ||
    body.so_khach_toi_thieu === undefined
      ? 1
      : parseInt(body.so_khach_toi_thieu, 10);
  const gioiHanLuot =
    body.gioi_han_luot === null || body.gioi_han_luot === '' || body.gioi_han_luot === undefined
      ? null
      : parseInt(body.gioi_han_luot, 10);
  const trangThai = body.trang_thai === 'TAM_DUNG' ? 'TAM_DUNG' : 'HOAT_DONG';
  const batDauLuc = body.bat_dau_luc || null;
  const ketThucLuc = body.ket_thuc_luc || null;

  if (!ma || !/^[A-Z0-9_-]{3,50}$/.test(ma)) {
    return {
      loi: 'Mã khuyến mãi phải từ 3-50 ký tự (chữ in hoa, số, _ hoặc -)'
    };
  }
  if (!tieuDe) {
    return { loi: 'Vui lòng nhập tiêu đề khuyến mãi' };
  }
  if (!Number.isFinite(giaTri) || giaTri <= 0) {
    return { loi: 'Giá trị giảm phải lớn hơn 0' };
  }
  if (loaiGiam === 'PHAN_TRAM' && giaTri > 100) {
    return { loi: 'Mức giảm phần trăm tối đa là 100%' };
  }
  if (giamToiDa !== null && (!Number.isFinite(giamToiDa) || giamToiDa < 0)) {
    return { loi: 'Giảm tối đa không hợp lệ' };
  }
  if (!Number.isFinite(donToiThieu) || donToiThieu < 0) {
    return { loi: 'Đơn tối thiểu không hợp lệ' };
  }
  if (!Number.isInteger(soKhachToiThieu) || soKhachToiThieu < 1) {
    return { loi: 'Số khách tối thiểu phải từ 1 trở lên' };
  }
  if (gioiHanLuot !== null && (!Number.isInteger(gioiHanLuot) || gioiHanLuot < 1)) {
    return { loi: 'Giới hạn lượt sử dụng phải lớn hơn 0' };
  }
  if (batDauLuc && ketThucLuc && new Date(batDauLuc) > new Date(ketThucLuc)) {
    return { loi: 'Thời gian kết thúc phải sau thời gian bắt đầu' };
  }

  return {
    duLieu: {
      ma,
      tieuDe,
      moTa,
      loaiGiam,
      giaTri,
      giamToiDa,
      donToiThieu,
      soKhachToiThieu,
      gioiHanLuot,
      trangThai,
      batDauLuc,
      ketThucLuc
    }
  };
}

/**
 * GET /khuyen-mai - Danh sách mã khuyến mãi đang còn hiệu lực (Công khai cho Flutter)
 */
router.get('/', async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const r = await truyVan(
      `SELECT id, ma, tieu_de, mo_ta, loai_giam, gia_tri, giam_toi_da,
              don_toi_thieu, so_khach_toi_thieu, gioi_han_luot, da_su_dung,
              bat_dau_luc, ket_thuc_luc, trang_thai, tao_luc
       FROM khuyen_mai
       WHERE trang_thai = 'HOAT_DONG'
         AND (bat_dau_luc IS NULL OR bat_dau_luc <= NOW())
         AND (ket_thuc_luc IS NULL OR ket_thuc_luc >= NOW())
         AND (gioi_han_luot IS NULL OR da_su_dung < gioi_han_luot)
       ORDER BY id ASC`
    );
    return res.status(200).json({
      thanhCong: true,
      tongSo: r.rows.length,
      duLieu: r.rows
    });
  } catch (error) {
    console.error('Lỗi API GET /khuyen-mai:', error);
    return res.status(500).json({
      thanhCong: false,
      thongBao: 'Lỗi máy chủ khi lấy danh sách khuyến mãi'
    });
  }
});

/**
 * POST /khuyen-mai/kiem-tra - Kiểm tra và tính thử tiền giảm theo mã
 */
router.post('/kiem-tra', async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const code = chuanHoaMaKhuyenMai(req.body.maKhuyenMai || req.body.ma);
    const tongGoc = Number(req.body.tongGoc || 0);
    const tongKhach = parseInt(req.body.tongKhach || 1, 10) || 1;

    if (!code) {
      return res.status(400).json({
        thanhCong: false,
        loi: 'Vui lòng nhập mã khuyến mãi'
      });
    }

    const r = await truyVan('SELECT * FROM khuyen_mai WHERE UPPER(ma) = $1', [code]);
    if (r.rowCount === 0) {
      return res.status(400).json({
        thanhCong: false,
        loi: `Mã khuyến mãi "${code}" không tồn tại hoặc đã hết hạn`
      });
    }

    const km = r.rows[0];
    const ketQua = tinhGiamGiaTuKhuyenMai(km, { tongGoc, tongKhach });
    return res.status(200).json({
      thanhCong: true,
      duLieu: {
        ...km,
        tien_giam: ketQua.tienGiam,
        tong_sau_giam: ketQua.tongSauGiam
      }
    });
  } catch (error) {
    return res.status(error.status || 500).json({
      thanhCong: false,
      loi: error.message || 'Lỗi máy chủ khi kiểm tra mã khuyến mãi'
    });
  }
});

/**
 * GET /khuyen-mai/quan-ly - Toàn bộ mã khuyến mãi cho Admin / Điều hành
 */
router.get('/quan-ly', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const { trang_thai, tu_khoa } = req.query;

    let sql = `
      SELECT id, ma, tieu_de, mo_ta, loai_giam, gia_tri, giam_toi_da,
             don_toi_thieu, so_khach_toi_thieu, gioi_han_luot, da_su_dung,
             bat_dau_luc, ket_thuc_luc, trang_thai, tao_luc
      FROM khuyen_mai
      WHERE 1=1
    `;
    const params = [];

    if (trang_thai && trang_thai !== 'TAT_CA') {
      params.push(trang_thai);
      sql += ` AND trang_thai = $${params.length}`;
    }
    if (tu_khoa && String(tu_khoa).trim()) {
      params.push(`%${String(tu_khoa).trim()}%`);
      sql += ` AND (ma ILIKE $${params.length} OR tieu_de ILIKE $${params.length} OR COALESCE(mo_ta, '') ILIKE $${params.length})`;
    }

    sql += ' ORDER BY id DESC';
    const r = await truyVan(sql, params);
    return res.status(200).json({
      thanhCong: true,
      tongSo: r.rows.length,
      duLieu: r.rows
    });
  } catch (error) {
    console.error('Lỗi API GET /khuyen-mai/quan-ly:', error);
    return res.status(500).json({
      thanhCong: false,
      thongBao: 'Lỗi máy chủ khi lấy danh sách khuyến mãi quản trị'
    });
  }
});

/**
 * POST /khuyen-mai - Tạo mới mã khuyến mãi (QUAN_TRI, DIEU_HANH)
 */
router.post('/', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const parsed = docDuLieuKhuyenMai(req.body);
    if (parsed.loi) {
      return res.status(400).json({ thanhCong: false, thongBao: parsed.loi });
    }
    const d = parsed.duLieu;

    const hienTaiRes = await truyVan(
      `SELECT km.*,
              (SELECT COUNT(*)::INT FROM dat_cho dc WHERE UPPER(dc.ma_khuyen_mai) = UPPER(km.ma)) AS so_don_da_dung
       FROM khuyen_mai km
       WHERE km.id = $1`,
      [id]
    );
    if (hienTaiRes.rowCount === 0) {
      return res.status(404).json({
        thanhCong: false,
        thongBao: 'Không tìm thấy mã khuyến mãi cần cập nhật'
      });
    }

    const hienTai = hienTaiRes.rows[0];
    const ktCapNhat = kiemTraCapNhatKhuyenMaiDaDung(hienTai, d, hienTai.so_don_da_dung);
    if (!ktCapNhat.hopLe) {
      return res.status(ktCapNhat.status).json({
        thanhCong: false,
        loi: ktCapNhat.loi,
        thongBao: ktCapNhat.loi
      });
    }

    const r = await truyVan(
      `INSERT INTO khuyen_mai (
         ma, tieu_de, mo_ta, loai_giam, gia_tri, giam_toi_da,
         don_toi_thieu, so_khach_toi_thieu, gioi_han_luot,
         bat_dau_luc, ket_thuc_luc, trang_thai
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
       RETURNING *`,
      [
        d.ma,
        d.tieuDe,
        d.moTa,
        d.loaiGiam,
        d.giaTri,
        d.giamToiDa,
        d.donToiThieu,
        d.soKhachToiThieu,
        d.gioiHanLuot,
        d.batDauLuc,
        d.ketThucLuc,
        d.trangThai
      ]
    );

    return res.status(201).json({
      thanhCong: true,
      thongBao: `Đã thêm mã khuyến mãi ${d.ma}`,
      duLieu: r.rows[0]
    });
  } catch (error) {
    if (error.code === '23505') {
      return res.status(409).json({
        thanhCong: false,
        thongBao: 'Mã khuyến mãi này đã tồn tại'
      });
    }
    console.error('Lỗi API POST /khuyen-mai:', error);
    return res.status(500).json({
      thanhCong: false,
      thongBao: 'Lỗi máy chủ khi thêm mã khuyến mãi'
    });
  }
});

/**
 * PUT /khuyen-mai/:id - Cập nhật mã khuyến mãi (QUAN_TRI, DIEU_HANH)
 */
router.put('/:id', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const id = parseInt(req.params.id, 10);
    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({ thanhCong: false, thongBao: 'ID khuyến mãi không hợp lệ' });
    }

    const parsed = docDuLieuKhuyenMai(req.body);
    if (parsed.loi) {
      return res.status(400).json({ thanhCong: false, thongBao: parsed.loi });
    }
    const d = parsed.duLieu;

    const hienTaiRes = await truyVan(
      `SELECT km.*,
              (SELECT COUNT(*)::INT FROM dat_cho dc WHERE UPPER(dc.ma_khuyen_mai) = UPPER(km.ma)) AS so_don_da_dung
       FROM khuyen_mai km
       WHERE km.id = $1`,
      [id]
    );
    if (hienTaiRes.rowCount === 0) {
      return res.status(404).json({
        thanhCong: false,
        thongBao: 'Không tìm thấy mã khuyến mãi cần cập nhật'
      });
    }

    const hienTai = hienTaiRes.rows[0];
    const ktCapNhat = kiemTraCapNhatKhuyenMaiDaDung(hienTai, d, hienTai.so_don_da_dung);
    if (!ktCapNhat.hopLe) {
      return res.status(ktCapNhat.status).json({
        thanhCong: false,
        loi: ktCapNhat.loi,
        thongBao: ktCapNhat.loi
      });
    }

    const r = await truyVan(
      `UPDATE khuyen_mai
       SET ma = $1,
           tieu_de = $2,
           mo_ta = $3,
           loai_giam = $4,
           gia_tri = $5,
           giam_toi_da = $6,
           don_toi_thieu = $7,
           so_khach_toi_thieu = $8,
           gioi_han_luot = $9,
           bat_dau_luc = $10,
           ket_thuc_luc = $11,
           trang_thai = $12
       WHERE id = $13
       RETURNING *`,
      [
        d.ma,
        d.tieuDe,
        d.moTa,
        d.loaiGiam,
        d.giaTri,
        d.giamToiDa,
        d.donToiThieu,
        d.soKhachToiThieu,
        d.gioiHanLuot,
        d.batDauLuc,
        d.ketThucLuc,
        d.trangThai,
        id
      ]
    );

    if (r.rowCount === 0) {
      return res.status(404).json({
        thanhCong: false,
        thongBao: 'Không tìm thấy mã khuyến mãi cần cập nhật'
      });
    }

    return res.status(200).json({
      thanhCong: true,
      thongBao: `Đã cập nhật mã khuyến mãi ${d.ma}`,
      duLieu: r.rows[0]
    });
  } catch (error) {
    if (error.code === '23505') {
      return res.status(409).json({
        thanhCong: false,
        thongBao: 'Mã khuyến mãi bị trùng với mã khác'
      });
    }
    console.error('Lỗi API PUT /khuyen-mai/:id:', error);
    return res.status(500).json({
      thanhCong: false,
      thongBao: 'Lỗi máy chủ khi cập nhật mã khuyến mãi'
    });
  }
});

/**
 * DELETE /khuyen-mai/:id - Xóa hoặc tạm dừng nếu đã có lượt sử dụng
 */
router.delete('/:id', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const id = parseInt(req.params.id, 10);
    const kt = await truyVan(
      `SELECT km.id, km.ma, km.da_su_dung,
              (SELECT COUNT(*)::INT FROM dat_cho dc WHERE UPPER(dc.ma_khuyen_mai) = UPPER(km.ma)) AS so_don_da_dung
       FROM khuyen_mai km
       WHERE km.id = $1`,
      [id]
    );
    if (kt.rowCount === 0) {
      return res.status(404).json({
        thanhCong: false,
        thongBao: 'Không tìm thấy mã khuyến mãi'
      });
    }

    const row = kt.rows[0];
    const luotDungThuc = Math.max(Number(row.da_su_dung || 0), Number(row.so_don_da_dung || 0));
    if (luotDungThuc > 0) {
      await truyVan("UPDATE khuyen_mai SET trang_thai = 'TAM_DUNG' WHERE id = $1", [id]);
      return res.status(200).json({
        thanhCong: true,
        hanhDong: 'TAM_DUNG',
        thongBao: `Mã ${row.ma} đã có ${luotDungThuc} lượt sử dụng nên đã chuyển sang TẠM DỪNG`
      });
    }

    await truyVan('DELETE FROM khuyen_mai WHERE id = $1', [id]);
    return res.status(200).json({
      thanhCong: true,
      hanhDong: 'XOA',
      thongBao: `Đã xóa mã khuyến mãi ${row.ma}`
    });
  } catch (error) {
    console.error('Lỗi API DELETE /khuyen-mai/:id:', error);
    return res.status(500).json({
      thanhCong: false,
      thongBao: 'Lỗi máy chủ khi xóa mã khuyến mãi'
    });
  }
});

module.exports = router;
