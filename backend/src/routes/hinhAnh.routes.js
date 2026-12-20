const express = require('express');
const router = express.Router();
const { truyVan } = require('../db');
const { xacThuc, choPhep } = require('../middleware/auth');

const ALLOWED_MIME = new Set(['image/jpeg', 'image/jpg', 'image/png', 'image/webp']);
const MAX_IMAGE_BYTES = 4 * 1024 * 1024; // 4MB

let khoiTaoBangPromise = null;

function damBaoBangHinhAnh() {
  if (!khoiTaoBangPromise) {
    khoiTaoBangPromise = truyVan(`
      CREATE TABLE IF NOT EXISTS hinh_anh (
        id SERIAL PRIMARY KEY,
        ten_file VARCHAR(255),
        mime_type VARCHAR(50) NOT NULL DEFAULT 'image/jpeg',
        du_lieu BYTEA NOT NULL,
        nguoi_tao_id INT REFERENCES nguoi_dung(id) ON DELETE SET NULL,
        tao_luc TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    `).catch((err) => {
      khoiTaoBangPromise = null;
      throw err;
    });
  }
  return khoiTaoBangPromise;
}

function tachBase64VaMime(rawData, rawMime) {
  let str = typeof rawData === 'string' ? rawData.trim() : '';
  let mime = typeof rawMime === 'string' ? rawMime.trim().toLowerCase() : 'image/jpeg';

  const match = str.match(/^data:(image\/[a-zA-Z0-9.+-]+);base64,(.+)$/s);
  if (match) {
    mime = match[1].toLowerCase();
    str = match[2].trim();
  }
  if (mime === 'image/jpg') mime = 'image/jpeg';
  return { base64: str, mime };
}

// POST /hinh-anh/upload - Tai anh tu App Admin, luu ben vao PostgreSQL (Supabase)
router.post('/upload', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  try {
    await damBaoBangHinhAnh();
    const { dataBase64, data_base64, mimeType, mime_type, tenFile, ten_file } = req.body || {};
    const { base64, mime } = tachBase64VaMime(dataBase64 ?? data_base64, mimeType ?? mime_type);

    if (!base64) {
      return res.status(400).json({
        thanhCong: false,
        loi: 'Thiếu dữ liệu hình ảnh (dataBase64)',
        thongBao: 'Thiếu dữ liệu hình ảnh'
      });
    }
    if (!ALLOWED_MIME.has(mime)) {
      return res.status(400).json({
        thanhCong: false,
        loi: 'Định dạng ảnh không hỗ trợ (chỉ chấp nhận JPG, PNG, WEBP)',
        thongBao: 'Định dạng ảnh không hỗ trợ (chỉ chấp nhận JPG, PNG, WEBP)'
      });
    }

    const buffer = Buffer.from(base64, 'base64');
    if (!buffer.length || buffer.length > MAX_IMAGE_BYTES) {
      return res.status(400).json({
        thanhCong: false,
        loi: 'Kích thước ảnh không hợp lệ (tối đa 4MB)',
        thongBao: 'Kích thước ảnh không hợp lệ (tối đa 4MB)'
      });
    }

    const fileName = String(tenFile ?? ten_file ?? 'tour.jpg').trim().slice(0, 255) || 'tour.jpg';
    const r = await truyVan(
      `INSERT INTO hinh_anh (ten_file, mime_type, du_lieu, nguoi_tao_id)
       VALUES ($1, $2, $3, $4)
       RETURNING id, ten_file, mime_type, tao_luc`,
      [fileName, mime, buffer, req.nguoiDung.id]
    );

    const id = r.rows[0].id;
    const forwardedProto = String(req.headers['x-forwarded-proto'] || '').split(',')[0].trim();
    const proto = forwardedProto || req.protocol || 'https';
    const host = req.get('host');
    const url = `${proto}://${host}/hinh-anh/${id}`;

    return res.status(201).json({
      thanhCong: true,
      id,
      url,
      anh_url: url,
      kichThuoc: buffer.length,
      thongBao: 'Tải ảnh lên máy chủ thành công'
    });
  } catch (error) {
    console.error('Lỗi API POST /hinh-anh/upload:', error);
    return res.status(500).json({
      thanhCong: false,
      loi: 'Lỗi máy chủ khi tải ảnh lên',
      thongBao: 'Lỗi máy chủ khi tải ảnh lên'
    });
  }
});

// GET /hinh-anh/:id - Tra anh cong khai cho ca Admin Android va Client Flutter
router.get('/:id', async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    if (!Number.isInteger(id) || id <= 0 || String(id) !== String(req.params.id).trim()) {
      return res.status(400).json({ loi: 'Mã hình ảnh không hợp lệ' });
    }
    await damBaoBangHinhAnh();
    const r = await truyVan('SELECT mime_type, du_lieu FROM hinh_anh WHERE id = $1', [id]);
    if (r.rowCount === 0) {
      return res.status(404).json({ loi: 'Không tìm thấy hình ảnh' });
    }
    res.set('Content-Type', r.rows[0].mime_type || 'image/jpeg');
    res.set('Cache-Control', 'public, max-age=31536000, immutable');
    return res.status(200).send(r.rows[0].du_lieu);
  } catch (error) {
    console.error('Lỗi API GET /hinh-anh/:id:', error);
    return res.status(500).json({ loi: 'Lỗi máy chủ khi đọc hình ảnh' });
  }
});

module.exports = router;
module.exports.damBaoBangHinhAnh = damBaoBangHinhAnh;
