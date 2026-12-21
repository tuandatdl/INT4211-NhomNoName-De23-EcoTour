const express = require('express');
const router = express.Router();
const { truyVan } = require('../db');
const { xacThuc } = require('../middleware/auth');

let khoiTaoBangPromise = null;

function damBaoBangThongBao() {
  if (!khoiTaoBangPromise) {
    khoiTaoBangPromise = (async () => {
      await truyVan(`
        CREATE TABLE IF NOT EXISTS thong_bao (
          id SERIAL PRIMARY KEY,
          nguoi_dung_id INT NOT NULL REFERENCES nguoi_dung(id) ON DELETE CASCADE,
          dat_cho_id INT REFERENCES dat_cho(id) ON DELETE CASCADE,
          loai VARCHAR(30) NOT NULL DEFAULT 'DAT_CHO',
          tieu_de VARCHAR(255) NOT NULL,
          noi_dung TEXT NOT NULL,
          da_doc BOOLEAN NOT NULL DEFAULT FALSE,
          tao_luc TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      `);
      await truyVan(
        `CREATE INDEX IF NOT EXISTS idx_thong_bao_user_time ON thong_bao(nguoi_dung_id, tao_luc DESC)`
      );
      await truyVan(
        `CREATE INDEX IF NOT EXISTS idx_thong_bao_dat_cho ON thong_bao(dat_cho_id)`
      );
    })().catch((err) => {
      khoiTaoBangPromise = null;
      throw err;
    });
  }
  return khoiTaoBangPromise;
}

/**
 * Ghi nhan 1 thong bao cap nhat trang thai chuyen di cho khach hang.
 * Dung duoc ca ben trong transaction (truyen pg client) hoac ben ngoai (null -> truyVan).
 */
async function taoThongBao(client, { nguoiDungId, datChoId = null, loai, tieuDe, noiDung }) {
  if (!nguoiDungId || !tieuDe || !noiDung) return;
  try {
    await damBaoBangThongBao();
    const sql = `
      INSERT INTO thong_bao (nguoi_dung_id, dat_cho_id, loai, tieu_de, noi_dung, da_doc, tao_luc)
      VALUES ($1, $2, $3, $4, $5, FALSE, NOW())
    `;
    const params = [nguoiDungId, datChoId, loai || 'DAT_CHO', tieuDe, noiDung];
    if (client && typeof client.query === 'function') {
      await client.query(sql, params);
    } else {
      await truyVan(sql, params);
    }
  } catch (err) {
    console.error('[ECOTOUR-THONGBAO] Khong ghi duoc thong bao:', err.message);
  }
}

/**
 * Bo sung thong bao khoi tao cho cac don dat cho cu cua nguoi dung chua co ban ghi trong thong_bao
 * de man hinh Thong bao luon phan anh day du tien trinh chuyen di da dat / hoan tat / da huy.
 */
async function dongBoThongBaoDonCu(nguoiDungId) {
  await truyVan(
    `INSERT INTO thong_bao (nguoi_dung_id, dat_cho_id, loai, tieu_de, noi_dung, da_doc, tao_luc)
     SELECT
       dc.khach_id,
       dc.id,
       CASE
         WHEN dc.trang_thai = 'DA_HUY' OR s.trang_thai = 'DA_HUY' THEN 'DA_HUY'
         WHEN dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')
              OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')) THEN 'HOAN_TAT'
         WHEN dc.trang_thai = 'DA_CHECKIN' THEN 'DA_CHECKIN'
         WHEN s.trang_thai = 'KHOI_HANH' THEN 'KHOI_HANH'
         ELSE 'DAT_CHO'
       END AS loai,
       CASE
         WHEN dc.trang_thai = 'DA_HUY' OR s.trang_thai = 'DA_HUY'
           THEN 'Chuyến đi đã bị hủy (' || dc.ma_ve || ')'
         WHEN dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')
              OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT'))
           THEN 'Chuyến đi đã hoàn tất (' || dc.ma_ve || ')'
         WHEN dc.trang_thai = 'DA_CHECKIN'
           THEN 'Đã điểm danh lên xe/tàu (' || dc.ma_ve || ')'
         WHEN s.trang_thai = 'KHOI_HANH'
           THEN 'Chuyến đi đang khởi hành (' || dc.ma_ve || ')'
         ELSE 'Đặt tour thành công (' || dc.ma_ve || ')'
       END AS tieu_de,
       CASE
         WHEN dc.trang_thai = 'DA_HUY' OR s.trang_thai = 'DA_HUY'
           THEN 'Đơn ' || dc.ma_ve || ' cho tour "' || t.ten || '" ngày ' || TO_CHAR(s.ngay_di, 'DD/MM/YYYY') ||
                CASE WHEN COALESCE(dc.tien_hoan, 0) > 0
                  THEN ' đã hủy (hoàn ' || TO_CHAR(dc.tien_hoan, 'FM999,999,999') || 'đ).'
                  ELSE ' đã được hủy.'
                END
         WHEN dc.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT')
              OR (dc.trang_thai = 'DA_CHECKIN' AND s.trang_thai IN ('HOAN_TAT', 'DA_HOAN_TAT'))
           THEN 'Tour "' || t.ten || '" ngày ' || TO_CHAR(s.ngay_di, 'DD/MM/YYYY') || ' đã hoàn tất. Bạn có thể gửi đánh giá cho tour và hướng dẫn viên!'
         WHEN dc.trang_thai = 'DA_CHECKIN'
           THEN 'Đoàn của bạn đã điểm danh thành công cho tour "' || t.ten || '" ngày ' || TO_CHAR(s.ngay_di, 'DD/MM/YYYY') || '. Chúc bạn có chuyến đi sinh thái vui vẻ!'
         WHEN s.trang_thai = 'KHOI_HANH'
           THEN 'Suất khởi hành ngày ' || TO_CHAR(s.ngay_di, 'DD/MM/YYYY') || ' của tour "' || t.ten || '" đang khởi hành.'
         ELSE 'Đơn ' || dc.ma_ve || ' cho tour "' || t.ten || '" ngày ' || TO_CHAR(s.ngay_di, 'DD/MM/YYYY') || ' đã được xác nhận. Vui lòng xuất trình mã QR tại điểm tập trung.'
       END AS noi_dung,
       FALSE,
       dc.dat_luc
     FROM dat_cho dc
     JOIN suat_khoi_hanh s ON s.id = dc.suat_id
     JOIN tour t ON t.id = s.tour_id
     WHERE dc.khach_id = $1
       AND NOT EXISTS (
         SELECT 1 FROM thong_bao tb
         WHERE tb.nguoi_dung_id = $1 AND tb.dat_cho_id = dc.id
       )
     ORDER BY dc.id DESC
     LIMIT 30`,
    [nguoiDungId]
  );
}

// GET /thong-bao - Lay danh sach thong bao cap nhat chuyen di cua khach dang dang nhap
router.get('/', xacThuc, async (req, res) => {
  try {
    await damBaoBangThongBao();
    await dongBoThongBaoDonCu(req.nguoiDung.id);

    const r = await truyVan(
      `SELECT tb.id, tb.dat_cho_id, tb.loai, tb.tieu_de, tb.noi_dung, tb.da_doc, tb.tao_luc,
              dc.ma_ve, dc.trang_thai AS trang_thai_don, dc.tong_tien, dc.tien_hoan,
              s.ngay_di, s.gio_tap_trung, s.trang_thai AS trang_thai_suat,
              t.id AS tour_id, t.ten AS ten_tour, t.anh_url AS anh_tour,
              EXISTS (SELECT 1 FROM danh_gia dg WHERE dg.dat_cho_id = dc.id) AS da_danh_gia
       FROM thong_bao tb
       LEFT JOIN dat_cho dc ON dc.id = tb.dat_cho_id
       LEFT JOIN suat_khoi_hanh s ON s.id = dc.suat_id
       LEFT JOIN tour t ON t.id = s.tour_id
       WHERE tb.nguoi_dung_id = $1
       ORDER BY tb.tao_luc DESC, tb.id DESC
       LIMIT 60`,
      [req.nguoiDung.id]
    );

    const soChuaDoc = r.rows.filter((x) => !x.da_doc).length;
    return res.status(200).json({
      thanhCong: true,
      soChuaDoc,
      tongSo: r.rows.length,
      duLieu: r.rows
    });
  } catch (error) {
    console.error('Lỗi API GET /thong-bao:', error);
    return res.status(500).json({
      thanhCong: false,
      loi: 'Lỗi máy chủ khi tải thông báo chuyến đi'
    });
  }
});

// PATCH /thong-bao/doc-tat-ca - Danh dau da doc tat ca thong bao
router.patch('/doc-tat-ca', xacThuc, async (req, res) => {
  try {
    await damBaoBangThongBao();
    await truyVan(
      'UPDATE thong_bao SET da_doc = TRUE WHERE nguoi_dung_id = $1 AND da_doc = FALSE',
      [req.nguoiDung.id]
    );
    return res.status(200).json({
      thanhCong: true,
      thongBao: 'Đã đánh dấu đọc tất cả thông báo'
    });
  } catch (error) {
    console.error('Lỗi API PATCH /thong-bao/doc-tat-ca:', error);
    return res.status(500).json({
      thanhCong: false,
      loi: 'Lỗi máy chủ khi cập nhật thông báo'
    });
  }
});

// PATCH /thong-bao/:id/da-doc - Danh dau 1 thong bao da doc
router.patch('/:id/da-doc', xacThuc, async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (!Number.isInteger(id) || id <= 0) {
    return res.status(400).json({ thanhCong: false, loi: 'Mã thông báo không hợp lệ' });
  }
  try {
    await damBaoBangThongBao();
    await truyVan(
      'UPDATE thong_bao SET da_doc = TRUE WHERE id = $1 AND nguoi_dung_id = $2',
      [id, req.nguoiDung.id]
    );
    return res.status(200).json({ thanhCong: true });
  } catch (error) {
    console.error('Lỗi API PATCH /thong-bao/:id/da-doc:', error);
    return res.status(500).json({
      thanhCong: false,
      loi: 'Lỗi máy chủ khi đánh dấu đã đọc'
    });
  }
});

module.exports = router;
module.exports.damBaoBangThongBao = damBaoBangThongBao;
module.exports.taoThongBao = taoThongBao;
