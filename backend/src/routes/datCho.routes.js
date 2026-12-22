const express = require('express');
const crypto = require('crypto');
const { truyVan, trongGiaoDich } = require('../db');
const { xacThuc, choPhep } = require('../middleware/auth');
const {
  chuanHoaMaKhuyenMai,
  tinhGiamGiaTuKhuyenMai,
  kiemTraDieuKienHuyDon,
  damBaoCauTrucKhuyenMai
} = require('../utils/nghiepVu');
const { taoThongBao } = require('./thongBao.routes');

const router = express.Router();
const SDT_VN_REGEX = /^(0|\+84)[0-9]{9}$/;

let khoiTaoHanhKhachPromise = null;

/**
 * Dam bao cot sdt tren bang hanh_khach ton tai ngay ca khi CSDL duoc tao tu schema cu.
 */
function damBaoCauTrucHanhKhach() {
  if (!khoiTaoHanhKhachPromise) {
    khoiTaoHanhKhachPromise = truyVan(
      `ALTER TABLE hanh_khach ADD COLUMN IF NOT EXISTS sdt VARCHAR(20)`
    ).catch((err) => {
      khoiTaoHanhKhachPromise = null;
      throw err;
    });
  }
  return khoiTaoHanhKhachPromise;
}

// POST /dat-cho - Diem nhan ky thuat De 23: Giao dich kiem tra va tru cho co khoa dong FOR UPDATE
router.post('/', xacThuc, async (req, res) => {
  const { suatId, dsHanhKhach = [], dsDichVu = [], maKhuyenMai } = req.body;
  const khachId = req.nguoiDung.id;
  const suatIdNum = Number(suatId);
  const namHienTai = new Date().getFullYear();

  if (!Number.isInteger(suatIdNum) || suatIdNum <= 0 || !Array.isArray(dsHanhKhach) || dsHanhKhach.length === 0) {
    return res.status(400).json({ loi: 'Thiếu mã suất khởi hành hoặc danh sách hành khách' });
  }

  const danhSachChuanHoa = [];
  for (let idx = 0; idx < dsHanhKhach.length; idx++) {
    const hk = dsHanhKhach[idx] || {};
    if (!['NGUOI_LON', 'TRE_EM'].includes(hk.loaiVe)) {
      return res.status(400).json({ loi: 'Loại vé hành khách không hợp lệ' });
    }
    const hoTenRaw = typeof hk.hoTen === 'string' ? hk.hoTen.trim() : '';
    if (hoTenRaw.length > 0 && hoTenRaw.length < 2) {
      return res.status(400).json({ loi: 'Họ tên hành khách phải có ít nhất 2 ký tự nếu nhập' });
    }
    const hoTen = hoTenRaw.length >= 2 ? hoTenRaw : `Hành khách #${idx + 1}`;
    const hasNamSinh =
      hk.namSinh !== undefined &&
      hk.namSinh !== null &&
      String(hk.namSinh).trim() !== '' &&
      Number(hk.namSinh) !== 0;
    const namSinh = hasNamSinh ? Number(hk.namSinh) : null;
    const sdt = hk.sdt !== undefined && hk.sdt !== null
      ? String(hk.sdt).trim().replace(/[\s.-]/g, '')
      : '';
    const cccd = hk.cccd ? String(hk.cccd).trim() : '';

    if (namSinh !== null && (!Number.isInteger(namSinh) || namSinh < 1920 || namSinh > namHienTai)) {
      return res.status(400).json({ loi: `Năm sinh hành khách phải nằm trong khoảng 1920–${namHienTai}` });
    }
    if (sdt && !SDT_VN_REGEX.test(sdt)) {
      return res.status(400).json({ loi: 'Số điện thoại hành khách phải gồm 10 chữ số bắt đầu bằng 0 hoặc +84' });
    }
    if (cccd && !/^\d{9,12}$/.test(cccd)) {
      return res.status(400).json({ loi: 'Số CCCD/CMND hành khách phải gồm 9–12 chữ số' });
    }

    danhSachChuanHoa.push({
      hoTen,
      namSinh,
      sdt: sdt || null,
      cccd: cccd || null,
      loaiVe: hk.loaiVe
    });
  }

  try {
    await Promise.all([damBaoCauTrucKhuyenMai(), damBaoCauTrucHanhKhach()]);
    const ketQua = await trongGiaoDich(async (client) => {
      // 1. Khoa dong suat_khoi_hanh bang FOR UPDATE de chan 2 nguoi dat cung luc vuot so cho
      const suatRes = await client.query(
        `SELECT s.id, s.tour_id, s.ngay_di, s.so_cho, s.trang_thai,
                (s.ngay_di < (NOW() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date) AS da_qua_ngay,
                t.ten AS ten_tour, t.gia_nguoi_lon, t.gia_tre_em
         FROM suat_khoi_hanh s
         JOIN tour t ON t.id = s.tour_id
         WHERE s.id = $1
         FOR UPDATE OF s`,
        [suatIdNum]
      );

      if (suatRes.rowCount === 0) {
        const err = new Error('Không tìm thấy suất khởi hành');
        err.status = 404;
        throw err;
      }

      const suat = suatRes.rows[0];
      if (suat.trang_thai !== 'NHAN_KHACH' && suat.trang_thai !== 'MO_BAN') {
        const err = new Error('Suất khởi hành này đã khóa hoặc ngừng nhận khách');
        err.status = 409;
        throw err;
      }
      if (suat.da_qua_ngay) {
        const err = new Error('Suất khởi hành này đã quá ngày đi, không thể đặt thêm');
        err.status = 409;
        throw err;
      }

      // 2. Tinh so cho da dat trong cung giao dich sau khi da khoa dong
      const daDatRes = await client.query(
        `SELECT COALESCE(SUM(so_nguoi_lon + so_tre_em), 0)::int AS da_dat
         FROM dat_cho
         WHERE suat_id = $1 AND trang_thai != 'DA_HUY'`,
        [suatId]
      );

      const soChoConLai = suat.so_cho - daDatRes.rows[0].da_dat;
      const soNguoiLon = dsHanhKhach.filter((hk) => hk.loaiVe === 'NGUOI_LON').length;
      const soTreEm = dsHanhKhach.filter((hk) => hk.loaiVe === 'TRE_EM').length;
      const tongKhachDoan = soNguoiLon + soTreEm;

      if (tongKhachDoan > soChoConLai) {
        const err = new Error(`Chỉ còn ${soChoConLai} chỗ trống, không đủ cho đoàn ${tongKhachDoan} khách`);
        err.status = 409;
        throw err;
      }

      // 3. May chu tu tinh tien dich vu kem theo tu CSDL (gop trung ID neu co)
      const dvMap = new Map();
      for (const dv of dsDichVu) {
        const dvId = Number(dv.dichVuId);
        const soLuong = Number(dv.soLuong);
        if (!dvId || !Number.isFinite(soLuong) || soLuong <= 0) continue;
        if (!Number.isInteger(soLuong)) {
          const err = new Error('Số lượng dịch vụ kèm phải là số nguyên dương');
          err.status = 400;
          throw err;
        }
        dvMap.set(dvId, (dvMap.get(dvId) || 0) + soLuong);
      }

      let tienDichVu = 0;
      for (const [dvId, soLuong] of dvMap.entries()) {
        const dvRes = await client.query(
          'SELECT id, gia FROM dich_vu_kem WHERE id = $1',
          [dvId]
        );
        if (dvRes.rowCount === 0) {
          const err = new Error(`Dịch vụ kèm ID ${dvId} không tồn tại`);
          err.status = 400;
          throw err;
        }
        tienDichVu += Number(dvRes.rows[0].gia) * soLuong;
      }

      // 4. May chu tu tinh tong tien don dat cho, ap dung khuyen mai tu CSDL (neu co) va sinh ma ve QR
      const tongGoc =
        (soNguoiLon * Number(suat.gia_nguoi_lon)) +
        (soTreEm * Number(suat.gia_tre_em)) +
        tienDichVu;
      let km = { ma: null, tienGiam: 0 };
      const maCode = chuanHoaMaKhuyenMai(maKhuyenMai);
      if (maCode) {
        const kmRes = await client.query(
          'SELECT * FROM khuyen_mai WHERE UPPER(ma) = $1 FOR UPDATE',
          [maCode]
        );
        if (kmRes.rowCount === 0) {
          const err = new Error(`Mã khuyến mãi "${maCode}" không tồn tại hoặc đã hết hạn`);
          err.status = 400;
          throw err;
        }
        const kmRow = kmRes.rows[0];
        km = tinhGiamGiaTuKhuyenMai(kmRow, { tongGoc, tongKhach: tongKhachDoan });
        await client.query(
          'UPDATE khuyen_mai SET da_su_dung = da_su_dung + 1 WHERE id = $1',
          [kmRow.id]
        );
      }

      const tongTien = Math.max(0, tongGoc - km.tienGiam);
      const maVe = 'VE-CGVT-' + crypto.randomBytes(4).toString('hex').toUpperCase();

      const datChoRes = await client.query(
        `INSERT INTO dat_cho (
           suat_id, khach_id, so_nguoi_lon, so_tre_em, tong_tien,
           ma_khuyen_mai, tien_giam, tien_hoan, ma_ve, trang_thai
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, 0, $8, 'DA_XAC_NHAN')
         RETURNING *`,
        [suatId, khachId, soNguoiLon, soTreEm, tongTien, km.ma, km.tienGiam, maVe]
      );
      const donDat = datChoRes.rows[0];

      // 5. Luu danh sach hanh khach trong doan (ho_ten, nam_sinh, sdt khong bat buoc)
      const hanhKhachDaLuu = [];
      for (const hk of danhSachChuanHoa) {
        const hkRes = await client.query(
          `INSERT INTO hanh_khach (dat_cho_id, ho_ten, nam_sinh, sdt, cccd, loai_ve)
           VALUES ($1, $2, $3, $4, $5, $6)
           RETURNING *`,
          [donDat.id, hk.hoTen, hk.namSinh, hk.sdt, hk.cccd, hk.loaiVe]
        );
        hanhKhachDaLuu.push(hkRes.rows[0]);
      }

      // 6. Luu chi tiet dich vu kem theo
      for (const [dvId, soLuong] of dvMap.entries()) {
        await client.query(
          `INSERT INTO dat_dich_vu (dat_cho_id, dich_vu_id, so_luong)
           VALUES ($1, $2, $3)
           ON CONFLICT (dat_cho_id, dich_vu_id)
           DO UPDATE SET so_luong = EXCLUDED.so_luong`,
          [donDat.id, dvId, soLuong]
        );
      }

      // 7. Ghi nhan thong bao dat tour thanh cong
      await taoThongBao(client, {
        nguoiDungId: khachId,
        datChoId: donDat.id,
        loai: 'DAT_CHO',
        tieuDe: `Đặt tour thành công (${maVe})`,
        noiDung: `Bạn đã đặt thành công ${tongKhachDoan} chỗ cho tour "${suat.ten_tour}". Tổng thanh toán: ${Math.round(tongTien).toLocaleString('vi-VN')}đ.`
      });

      return {
        ...donDat,
        ma_khuyen_mai: km.ma,
        tien_giam: km.tienGiam,
        ten_tour: suat.ten_tour,
        ngay_di: suat.ngay_di,
        so_cho_con_lai_sau_khi_dat: soChoConLai - tongKhachDoan,
        hanh_khach: hanhKhachDaLuu
      };
    });

    return res.status(201).json(ketQua);
  } catch (e) {
    return res.status(e.status || 500).json({ loi: e.message || 'Lỗi máy chủ khi đặt chỗ' });
  }
});

// GET /dat-cho - Lay danh sach don dat cho (QUAN_TRI, DIEU_HANH)
router.get('/', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), async (req, res) => {
  await damBaoCauTrucKhuyenMai();
  const { suatId, trangThai } = req.query;
  let sql = `
    SELECT dc.id, dc.suat_id, dc.khach_id, dc.so_nguoi_lon, dc.so_tre_em, dc.tong_tien,
           dc.ma_khuyen_mai, dc.tien_giam, dc.tien_hoan, dc.ma_ve, dc.trang_thai, dc.dat_luc,
           nd.ho_ten AS ho_ten_khach, nd.sdt AS sdt_khach, nd.email AS email_khach,
           t.ten AS ten_tour, s.ngay_di, s.gio_tap_trung, s.diem_tap_trung,
           s.trang_thai AS trang_thai_suat
    FROM dat_cho dc
    JOIN nguoi_dung nd ON nd.id = dc.khach_id
    JOIN suat_khoi_hanh s ON s.id = dc.suat_id
    JOIN tour t ON t.id = s.tour_id
    WHERE 1=1
  `;
  const params = [];
  if (suatId) {
    params.push(Number(suatId));
    sql += ` AND dc.suat_id = $${params.length}`;
  }
  if (trangThai) {
    params.push(trangThai);
    sql += ` AND dc.trang_thai = $${params.length}`;
  }
  sql += ` ORDER BY dc.id DESC`;

  try {
    const r = await truyVan(sql, params);
    return res.status(200).json(r.rows);
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy danh sách đặt chỗ' });
  }
});

// GET /dat-cho/cua-toi - Lay danh sach don dat cho cua chinh khach hang dang dang nhap
router.get('/cua-toi', xacThuc, async (req, res) => {
  try {
    await damBaoCauTrucKhuyenMai();
    const sql = `
      SELECT dc.id, dc.suat_id, dc.so_nguoi_lon, dc.so_tre_em, dc.tong_tien,
             dc.ma_khuyen_mai, dc.tien_giam, dc.tien_hoan, dc.ma_ve, dc.trang_thai, dc.dat_luc,
             t.id AS tour_id, t.ten AS ten_tour, t.anh_url AS anh_tour,
             s.ngay_di, s.gio_tap_trung, s.diem_tap_trung, s.phuong_tien,
             s.trang_thai AS trang_thai_suat,
             EXISTS (SELECT 1 FROM danh_gia dg WHERE dg.dat_cho_id = dc.id) AS da_danh_gia
      FROM dat_cho dc
      JOIN suat_khoi_hanh s ON s.id = dc.suat_id
      JOIN tour t ON t.id = s.tour_id
      WHERE dc.khach_id = $1
      ORDER BY dc.id DESC
    `;
    const r = await truyVan(sql, [req.nguoiDung.id]);
    return res.status(200).json(r.rows);
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy danh sách đặt chỗ của bạn' });
  }
});

// GET /dat-cho/:id/ve - Lay thong tin ve dien tu QR kem hanh khach, dich vu va diem danh
router.get('/:id/ve', xacThuc, async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (!Number.isInteger(id) || id <= 0 || String(id) !== String(req.params.id).trim()) {
    return res.status(400).json({ loi: 'Mã đơn đặt chỗ không hợp lệ' });
  }

  try {
    await Promise.all([damBaoCauTrucKhuyenMai(), damBaoCauTrucHanhKhach()]);
    const dcRes = await truyVan(
      `SELECT dc.id, dc.suat_id, dc.khach_id, dc.so_nguoi_lon, dc.so_tre_em,
              dc.tong_tien, dc.ma_khuyen_mai, dc.tien_giam, dc.tien_hoan,
              dc.ma_ve, dc.trang_thai, dc.dat_luc,
              nd.ho_ten AS ho_ten_khach, nd.sdt AS sdt_khach,
              t.ten AS ten_tour, t.so_ngay,
              s.ngay_di, s.gio_tap_trung, s.diem_tap_trung, s.phuong_tien,
              s.trang_thai AS trang_thai_suat,
              EXISTS (SELECT 1 FROM danh_gia dg WHERE dg.dat_cho_id = dc.id) AS da_danh_gia,
              hdv.ho_ten AS ho_ten_hdv, hdv.sdt AS sdt_hdv
       FROM dat_cho dc
       JOIN nguoi_dung nd ON nd.id = dc.khach_id
       JOIN suat_khoi_hanh s ON s.id = dc.suat_id
       JOIN tour t ON t.id = s.tour_id
       LEFT JOIN huong_dan_vien hdv ON hdv.id = s.hdv_id
       WHERE dc.id = $1`,
      [id]
    );

    if (dcRes.rowCount === 0) {
      return res.status(404).json({ loi: 'Không tìm thấy vé hoặc đơn đặt chỗ' });
    }

    const donDat = dcRes.rows[0];

    // Kiem tra quyen: chu don hoac QUAN_TRI / DIEU_HANH
    const laChuDon = donDat.khach_id === req.nguoiDung.id;
    const laNhanVien = ['QUAN_TRI', 'DIEU_HANH'].includes(req.nguoiDung.vaiTro);
    if (!laChuDon && !laNhanVien) {
      return res.status(403).json({ loi: 'Bạn không có quyền xem vé này' });
    }

    // Lay danh sach hanh khach va trang thai diem danh
    const hkRes = await truyVan(
      `SELECT hk.id, hk.ho_ten, hk.nam_sinh, hk.sdt, hk.cccd, hk.loai_ve,
              dd.id AS diem_danh_id, dd.thoi_diem AS thoi_diem_diem_danh
       FROM hanh_khach hk
       LEFT JOIN diem_danh_tour dd ON dd.hanh_khach_id = hk.id AND dd.dat_cho_id = hk.dat_cho_id
       WHERE hk.dat_cho_id = $1
       ORDER BY hk.id ASC`,
      [id]
    );

    // Lay danh sach dich vu kem theo
    const dvRes = await truyVan(
      `SELECT dv.id, dv.ten, dv.gia, dv.don_vi, ddv.so_luong
       FROM dat_dich_vu ddv
       JOIN dich_vu_kem dv ON dv.id = ddv.dich_vu_id
       WHERE ddv.dat_cho_id = $1`,
      [id]
    );

    return res.status(200).json({
      ...donDat,
      hanh_khach: hkRes.rows,
      dich_vu_kem: dvRes.rows,
      da_diem_danh_du: hkRes.rows.length > 0 && hkRes.rows.every((hk) => hk.diem_danh_id !== null)
    });
  } catch (e) {
    return res.status(500).json({ loi: 'Lỗi máy chủ khi lấy thông tin vé điện tử' });
  }
});

// PATCH /dat-cho/:id/huy - Huy dat tour va tu dong tinh tien hoan theo chinh sach
router.patch('/:id/huy', xacThuc, async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (!Number.isInteger(id) || id <= 0 || String(id) !== String(req.params.id).trim()) {
    return res.status(400).json({ loi: 'Mã đơn đặt chỗ không hợp lệ' });
  }

  try {
    await damBaoCauTrucHanhKhach();
    const ketQua = await trongGiaoDich(async (client) => {
      // 1. Khoa dong don dat cho va lay thong tin khoi hanh
      const donRes = await client.query(
        `SELECT dc.*, TO_CHAR(s.ngay_di, 'YYYY-MM-DD') AS ngay_di_str,
                s.ngay_di, s.gio_tap_trung, s.trang_thai AS trang_thai_suat
         FROM dat_cho dc
         JOIN suat_khoi_hanh s ON s.id = dc.suat_id
         WHERE dc.id = $1
         FOR UPDATE OF dc`,
        [id]
      );

      if (donRes.rowCount === 0) {
        const err = new Error('Không tìm thấy đơn đặt chỗ');
        err.status = 404;
        throw err;
      }

      const don = donRes.rows[0];

      // 2. Kiem tra quyen: chu don hoac QUAN_TRI
      const laChuDon = don.khach_id === req.nguoiDung.id;
      const laQuanTri = req.nguoiDung.vaiTro === 'QUAN_TRI';
      if (!laChuDon && !laQuanTri) {
        const err = new Error('Bạn không có quyền hủy đơn đặt chỗ này');
        err.status = 403;
        throw err;
      }

      // Kiem tra trang thai don va trang thai suat khoi hanh
      const checkHuy = kiemTraDieuKienHuyDon(don);
      if (!checkHuy.hopLe) {
        const err = new Error(checkHuy.loi);
        err.status = checkHuy.status;
        throw err;
      }

      // 3. Tinh so gio con lai tu hien tai den luc khoi hanh (theo gio Viet Nam UTC+7)
      const gioBatDau = (don.gio_tap_trung || '07:00').split('-')[0].trim();
      const gioClean = gioBatDau.length === 5 ? `${gioBatDau}:00` : gioBatDau;

      const timeDiffRes = await client.query(
        `SELECT EXTRACT(EPOCH FROM ((($1::date + $2::time) AT TIME ZONE 'Asia/Ho_Chi_Minh') - CURRENT_TIMESTAMP)) / 3600 AS so_gio_con_lai`,
        [don.ngay_di_str, gioClean]
      );
      const soGioConLai = parseFloat(timeDiffRes.rows[0].so_gio_con_lai);

      // 4. Tra cuu chinh sach hoan tien tu CSDL
      let phanTramHoan = 0;
      if (soGioConLai > 0) {
        const csRes = await client.query(
          `SELECT phan_tram_hoan
           FROM chinh_sach_huy
           WHERE so_gio_truoc <= $1
           ORDER BY so_gio_truoc DESC
           LIMIT 1`,
          [Math.floor(soGioConLai)]
        );
        if (csRes.rowCount > 0) {
          phanTramHoan = csRes.rows[0].phan_tram_hoan;
        }
      }

      // 5. Tinh so tien hoan va cap nhat trang thai
      const tienHoan = Math.round((Number(don.tong_tien) * phanTramHoan) / 100);

      const updateRes = await client.query(
        `UPDATE dat_cho
         SET trang_thai = 'DA_HUY', tien_hoan = $1
         WHERE id = $2
         RETURNING *`,
        [tienHoan, id]
      );

      if (don.ma_khuyen_mai) {
        await client.query(
          `UPDATE khuyen_mai
           SET da_su_dung = GREATEST(0, da_su_dung - 1)
           WHERE UPPER(ma) = UPPER($1)`,
          [don.ma_khuyen_mai]
        );
      }

      // 6. Ghi nhan thong bao huy don & so tien hoan
      await taoThongBao(client, {
        nguoiDungId: don.khach_id,
        datChoId: don.id,
        loai: 'DA_HUY',
        tieuDe: `Đã hủy vé đặt tour (${don.ma_ve})`,
        noiDung: `Đơn ${don.ma_ve} ngày ${don.ngay_di_str} đã được hủy (${phanTramHoan}% hoàn tiền: ${tienHoan.toLocaleString('vi-VN')}đ). Số chỗ trống đã được giải phóng.`
      });

      return {
        ...updateRes.rows[0],
        phan_tram_hoan: phanTramHoan,
        so_gio_truoc_khoi_hanh: Math.round(soGioConLai * 10) / 10,
        thong_bao: `Hủy tour thành công. Số giờ trước khởi hành: ${Math.round(soGioConLai * 10) / 10}h. Mức hoàn tiền: ${phanTramHoan}%.`
      };
    });

    return res.status(200).json(ketQua);
  } catch (e) {
    return res.status(e.status || 500).json({ loi: e.message || 'Lỗi máy chủ khi hủy đặt chỗ' });
  }
});

// POST /dat-cho/diem-danh - Quet ma QR diem danh khach len xe/tau
async function xuLyDiemDanhTour(req, res) {
  const { maVe, datChoId, hanhKhachId } = req.body;
  const nguoiQuetId = req.nguoiDung.id;

  if (!maVe && !datChoId) {
    return res.status(400).json({ loi: 'Vui lòng cung cấp mã vé QR (maVe) hoặc mã đơn đặt chỗ (datChoId)' });
  }

  try {
    await damBaoCauTrucHanhKhach();
    const ketQua = await trongGiaoDich(async (client) => {
      let sql = `
        SELECT dc.id, dc.suat_id, dc.khach_id, dc.ma_ve, dc.trang_thai,
               nd.ho_ten AS ho_ten_khach, nd.sdt AS sdt_khach,
               t.ten AS ten_tour, s.ngay_di, s.gio_tap_trung, s.diem_tap_trung,
               s.trang_thai AS trang_thai_suat
        FROM dat_cho dc
        JOIN nguoi_dung nd ON nd.id = dc.khach_id
        JOIN suat_khoi_hanh s ON s.id = dc.suat_id
        JOIN tour t ON t.id = s.tour_id
        WHERE 1=1
      `;
      const params = [];
      if (maVe) {
        params.push(String(maVe).trim());
        sql += ` AND dc.ma_ve = $${params.length}`;
      } else {
        params.push(Number(datChoId));
        sql += ` AND dc.id = $${params.length}`;
      }
      sql += ' FOR UPDATE OF dc';

      const dcRes = await client.query(sql, params);
      if (dcRes.rowCount === 0) {
        const err = new Error('Vé hoặc đơn đặt chỗ không tồn tại trong hệ thống');
        err.status = 404;
        throw err;
      }

      const donDat = dcRes.rows[0];
      if (donDat.trang_thai === 'DA_HUY') {
        const err = new Error('Vé này đã bị hủy, không thể lên xe/tàu');
        err.status = 409;
        throw err;
      }
      if (donDat.trang_thai_suat === 'DA_HUY') {
        const err = new Error('Suất khởi hành của vé này đã bị hủy');
        err.status = 409;
        throw err;
      }
      if (['HOAN_TAT', 'DA_HOAN_TAT'].includes(donDat.trang_thai) || ['HOAN_TAT', 'DA_HOAN_TAT'].includes(donDat.trang_thai_suat)) {
        const err = new Error('Chuyến đi này đã hoàn tất, không thể điểm danh bổ sung');
        err.status = 409;
        throw err;
      }

      // Lay danh sach hanh khach cua don
      const hkRes = await client.query(
        `SELECT hk.id, hk.ho_ten, hk.loai_ve, hk.sdt, hk.cccd,
                dd.id AS diem_danh_id, dd.thoi_diem AS thoi_diem_diem_danh
         FROM hanh_khach hk
         LEFT JOIN diem_danh_tour dd ON dd.hanh_khach_id = hk.id AND dd.dat_cho_id = hk.dat_cho_id
         WHERE hk.dat_cho_id = $1
         ORDER BY hk.id ASC`,
        [donDat.id]
      );

      if (hkRes.rowCount === 0) {
        const err = new Error('Đơn đặt chỗ không có dữ liệu hành khách');
        err.status = 400;
        throw err;
      }

      const danhSachHanhKhach = hkRes.rows;
      let hanhKhachCanDiemDanh = [];

      if (hanhKhachId) {
        const timHk = danhSachHanhKhach.find((h) => h.id === Number(hanhKhachId));
        if (!timHk) {
          const err = new Error(`Không tìm thấy hành khách ID ${hanhKhachId} trong đoàn này`);
          err.status = 404;
          throw err;
        }
        if (timHk.diem_danh_id) {
          return {
            statusCode: 409,
            body: {
              loi: 'Hành khách này đã được điểm danh trước đó, không thể quét trùng lặp',
              donDat,
              hanhKhach: danhSachHanhKhach
            }
          };
        }
        hanhKhachCanDiemDanh.push(timHk);
      } else {
        // Quet theo maVe doan: diem danh cho tat ca hanh khach chua duoc diem danh
        hanhKhachCanDiemDanh = danhSachHanhKhach.filter((h) => !h.diem_danh_id);
        if (donDat.trang_thai === 'DA_CHECKIN' || hanhKhachCanDiemDanh.length === 0) {
          return {
            statusCode: 409,
            body: {
              loi: `Vé ${donDat.ma_ve} đã được điểm danh trước đó, không thể quét trùng lặp`,
              donDat,
              danhSachHanhKhach
            }
          };
        }
      }

      // Ghi nhan diem danh vao bang diem_danh_tour
      for (const hk of hanhKhachCanDiemDanh) {
        await client.query(
          `INSERT INTO diem_danh_tour (dat_cho_id, hanh_khach_id, thoi_diem, nguoi_quet_id)
           VALUES ($1, $2, NOW(), $3)`,
          [donDat.id, hk.id, nguoiQuetId]
        );
      }

      // Cap nhat trang thai don dat cho thanh DA_CHECKIN
      if (donDat.trang_thai !== 'DA_CHECKIN') {
        await client.query("UPDATE dat_cho SET trang_thai = 'DA_CHECKIN' WHERE id = $1", [donDat.id]);
      }

      await taoThongBao(client, {
        nguoiDungId: donDat.khach_id,
        datChoId: donDat.id,
        loai: 'DA_CHECKIN',
        tieuDe: `Đã điểm danh lên xe/tàu (${donDat.ma_ve})`,
        noiDung: `Đoàn ${hanhKhachCanDiemDanh.length} khách đã điểm danh thành công cho tour "${donDat.ten_tour}". Chúc bạn có chuyến đi sinh thái vui vẻ!`
      });

      // Lay lai danh sach hanh khach cap nhat
      const hkCapNhatRes = await client.query(
        `SELECT hk.id, hk.ho_ten, hk.loai_ve, hk.sdt, hk.cccd,
                dd.id AS diem_danh_id, dd.thoi_diem AS thoi_diem_diem_danh
         FROM hanh_khach hk
         LEFT JOIN diem_danh_tour dd ON dd.hanh_khach_id = hk.id AND dd.dat_cho_id = hk.dat_cho_id
         WHERE hk.dat_cho_id = $1
         ORDER BY hk.id ASC`,
        [donDat.id]
      );

      return {
        statusCode: 201,
        body: {
          thongBao: `Điểm danh thành công cho ${hanhKhachCanDiemDanh.length} hành khách`,
          soKhachVuaDiemDanh: hanhKhachCanDiemDanh.length,
          tongKhachTrongDoan: danhSachHanhKhach.length,
          donDat: {
            ...donDat,
            trang_thai: 'DA_CHECKIN'
          },
          danhSachHanhKhach: hkCapNhatRes.rows
        }
      };
    });

    return res.status(ketQua.statusCode).json(ketQua.body);
  } catch (e) {
    return res.status(e.status || 500).json({ loi: e.message || 'Lỗi máy chủ khi quét QR điểm danh' });
  }
}

router.post('/diem-danh', xacThuc, choPhep('QUAN_TRI', 'DIEU_HANH'), xuLyDiemDanhTour);

module.exports = router;
module.exports.xuLyDiemDanhTour = xuLyDiemDanhTour;
module.exports.damBaoCauTrucHanhKhach = damBaoCauTrucHanhKhach;
