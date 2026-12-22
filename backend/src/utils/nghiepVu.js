const { truyVan } = require('../db');

const KHUYEN_MAI_MAC_DINH = [
  {
    ma: 'ECOTOUR10',
    tieu_de: 'Giảm 10% tối đa 150.000đ',
    mo_ta: 'Ưu đãi dành cho mọi tour sinh thái Cần Giờ - Vũng Tàu',
    loai_giam: 'PHAN_TRAM',
    gia_tri: 10,
    giam_toi_da: 150000,
    don_toi_thieu: 0,
    so_khach_toi_thieu: 1,
    gioi_han_luot: 200,
    trang_thai: 'HOAT_DONG'
  },
  {
    ma: 'XANH50',
    tieu_de: 'Giảm ngay 50.000đ',
    mo_ta: 'Áp dụng cho đơn đặt chỗ từ 400.000đ trở lên',
    loai_giam: 'CO_DINH',
    gia_tri: 50000,
    giam_toi_da: null,
    don_toi_thieu: 400000,
    so_khach_toi_thieu: 1,
    gioi_han_luot: 150,
    trang_thai: 'HOAT_DONG'
  },
  {
    ma: 'NHOM4',
    tieu_de: 'Ưu đãi nhóm 100.000đ',
    mo_ta: 'Áp dụng cho đoàn đi từ 4 hành khách trở lên',
    loai_giam: 'CO_DINH',
    gia_tri: 100000,
    giam_toi_da: null,
    don_toi_thieu: 0,
    so_khach_toi_thieu: 4,
    gioi_han_luot: 100,
    trang_thai: 'HOAT_DONG'
  },
  {
    ma: 'LIENTUYEN100',
    tieu_de: 'Giảm 120.000đ tour Liên tuyến',
    mo_ta: 'Áp dụng cho đơn đặt từ 1.200.000đ trở lên',
    loai_giam: 'CO_DINH',
    gia_tri: 120000,
    giam_toi_da: null,
    don_toi_thieu: 1200000,
    so_khach_toi_thieu: 1,
    gioi_han_luot: 80,
    trang_thai: 'HOAT_DONG'
  }
];

function chuanHoaMaKhuyenMai(raw) {
  if (typeof raw !== 'string') return '';
  return raw.trim().toUpperCase();
}

function dinhDangTienVnd(soTien) {
  const n = Math.round(Number(soTien) || 0);
  return `${n.toLocaleString('vi-VN')}đ`;
}

function kiemTraMatKhauManh(pw, nhan = 'Mật khẩu') {
  const s = String(pw ?? '');
  if (s.length < 8) return `${nhan} phải có ít nhất 8 ký tự`;
  if (/\s/.test(s)) return `${nhan} không được chứa khoảng trắng`;
  if (!/[A-Z]/.test(s)) return `${nhan} phải chứa ít nhất 1 chữ in hoa (A-Z)`;
  if (!/[a-z]/.test(s)) return `${nhan} phải chứa ít nhất 1 chữ thường (a-z)`;
  if (!/[0-9]/.test(s)) return `${nhan} phải chứa ít nhất 1 chữ số (0-9)`;
  if (!/[^A-Za-z0-9\s]/.test(s)) {
    return `${nhan} phải chứa ít nhất 1 ký tự đặc biệt (VD: @, #, $, !, ...)`;
  }
  return null;
}

function taoLoiNghiepVu(thongBao, status = 400) {
  const err = new Error(thongBao);
  err.status = status;
  return err;
}

/**
 * Tinh so tien giam tu ban ghi bang khuyen_mai trong CSDL.
 * Nem loi HTTP 400 voi thong bao ro rang neu ma khong thoa dieu kien.
 */
function tinhGiamGiaTuKhuyenMai(km, { tongGoc, tongKhach, now = new Date() }) {
  if (!km) {
    throw taoLoiNghiepVu('Mã khuyến mãi không tồn tại hoặc đã hết hạn', 400);
  }
  if (km.trang_thai !== 'HOAT_DONG') {
    throw taoLoiNghiepVu(`Mã ${km.ma} hiện đang tạm ngưng áp dụng`, 400);
  }
  if (km.bat_dau_luc && now < new Date(km.bat_dau_luc)) {
    throw taoLoiNghiepVu(`Mã ${km.ma} chưa tới thời gian áp dụng`, 400);
  }
  if (km.ket_thuc_luc && now > new Date(km.ket_thuc_luc)) {
    throw taoLoiNghiepVu(`Mã ${km.ma} đã hết hạn sử dụng`, 400);
  }
  if (km.gioi_han_luot != null && Number(km.da_su_dung || 0) >= Number(km.gioi_han_luot)) {
    throw taoLoiNghiepVu(`Mã ${km.ma} đã hết lượt sử dụng`, 400);
  }

  const donToiThieu = Number(km.don_toi_thieu || 0);
  if (tongGoc < donToiThieu) {
    throw taoLoiNghiepVu(
      `Mã ${km.ma} chỉ áp dụng cho đơn từ ${dinhDangTienVnd(donToiThieu)} trở lên`,
      400
    );
  }

  const soKhachToiThieu = Number(km.so_khach_toi_thieu || 1);
  if (tongKhach < soKhachToiThieu) {
    throw taoLoiNghiepVu(
      `Mã ${km.ma} chỉ áp dụng cho đoàn từ ${soKhachToiThieu} khách trở lên`,
      400
    );
  }

  const giaTri = Number(km.gia_tri || 0);
  let tienGiam = 0;
  if (km.loai_giam === 'PHAN_TRAM') {
    tienGiam = Math.round((tongGoc * giaTri) / 100);
    const giamToiDa = km.giam_toi_da != null ? Number(km.giam_toi_da) : 0;
    if (giamToiDa > 0) {
      tienGiam = Math.min(tienGiam, Math.round(giamToiDa));
    }
  } else {
    tienGiam = Math.round(giaTri);
  }

  tienGiam = Math.min(Math.max(0, tienGiam), Math.max(0, Math.round(tongGoc)));
  return {
    ma: km.ma,
    tienGiam,
    tongSauGiam: Math.max(0, Math.round(tongGoc) - tienGiam)
  };
}

/**
 * Kiem tra rang buoc cap nhat voucher da co luot su dung:
 * Khong cho sua ma, hinh thuc giam, gia tri giam, giam toi da, don toi thieu, so khach toi thieu
 * hoac giam gioi han luot xuong thap hon so luot da dung.
 */
function kiemTraCapNhatKhuyenMaiDaDung(cu, moi, soDonDaDung = 0) {
  const luotDaDung = Math.max(Number(cu?.da_su_dung || 0), Number(soDonDaDung || 0));
  if (luotDaDung <= 0) {
    return { hopLe: true };
  }

  const maCu = chuanHoaMaKhuyenMai(cu.ma);
  const maMoi = chuanHoaMaKhuyenMai(moi.ma);
  const loaiCu = cu.loai_giam === 'PHAN_TRAM' ? 'PHAN_TRAM' : 'CO_DINH';
  const loaiMoi = moi.loaiGiam === 'PHAN_TRAM' ? 'PHAN_TRAM' : 'CO_DINH';
  const giaCu = Number(cu.gia_tri || 0);
  const giaMoi = Number(moi.giaTri || 0);
  const tranCu = cu.giam_toi_da == null ? null : Number(cu.giam_toi_da);
  const tranMoi = moi.giamToiDa == null ? null : Number(moi.giamToiDa);
  const donMinCu = Number(cu.don_toi_thieu || 0);
  const donMinMoi = Number(moi.donToiThieu || 0);
  const khachMinCu = Number(cu.so_khach_toi_thieu || 1);
  const khachMinMoi = Number(moi.soKhachToiThieu || 1);

  const tranKhac =
    loaiCu === 'PHAN_TRAM' &&
    ((tranCu == null) !== (tranMoi == null) ||
      (tranCu != null && tranMoi != null && Math.abs(tranCu - tranMoi) > 0.001));

  if (
    maCu !== maMoi ||
    loaiCu !== loaiMoi ||
    Math.abs(giaCu - giaMoi) > 0.001 ||
    tranKhac ||
    Math.abs(donMinCu - donMinMoi) > 0.001 ||
    khachMinCu !== khachMinMoi
  ) {
    return {
      hopLe: false,
      status: 409,
      loi: `Voucher ${maCu} đã có ${luotDaDung} lượt sử dụng, không được sửa mã, hình thức giảm, giá trị giảm hoặc điều kiện áp dụng`
    };
  }

  if (moi.gioiHanLuot != null && Number(moi.gioiHanLuot) < luotDaDung) {
    return {
      hopLe: false,
      status: 409,
      loi: `Giới hạn lượt sử dụng không thể nhỏ hơn số lượt đã dùng (${luotDaDung})`
    };
  }

  return { hopLe: true };
}

/**
 * Kiem tra quyen va trang thai don dat cho truoc khi cho phep gui danh gia.
 * Chi cho phep danh gia sau khi chuyen di da HOAN_TAT (khach da check-in & suat hoan tat,
 * hoac don o trang thai HOAN_TAT), khong bi huy va moi don chi danh gia 1 lan.
 */
function kiemTraDieuKienDanhGia(don, nguoiDungId, options = {}) {
  const { daDanhGia = false } = options;
  if (!don) {
    return { hopLe: false, status: 404, loi: 'Không tìm thấy đơn đặt chỗ để đánh giá' };
  }
  if (Number(don.khach_id) !== Number(nguoiDungId)) {
    return { hopLe: false, status: 403, loi: 'Bạn chỉ có thể đánh giá đơn đặt chỗ của chính mình' };
  }
  if (don.trang_thai === 'DA_HUY') {
    return { hopLe: false, status: 400, loi: 'Không thể đánh giá đơn đặt chỗ đã hủy' };
  }
  if (daDanhGia) {
    return { hopLe: false, status: 409, loi: 'Đơn đặt chỗ này đã được đánh giá trước đó' };
  }

  const coTrangThaiSuat = Boolean(don.trang_thai_suat && String(don.trang_thai_suat).trim());
  const suatDangKhoiHanh = don.trang_thai_suat === 'KHOI_HANH' || don.trang_thai === 'KHOI_HANH';
  const suatDaHoanTat = ['HOAN_TAT', 'DA_HOAN_TAT'].includes(don.trang_thai_suat);
  const donDaHoanTat = ['HOAN_TAT', 'DA_HOAN_TAT'].includes(don.trang_thai);
  const hopLeTheoSuat = coTrangThaiSuat
    ? (suatDaHoanTat && (donDaHoanTat || don.trang_thai === 'DA_CHECKIN'))
    : donDaHoanTat;

  if (suatDangKhoiHanh || !hopLeTheoSuat) {
    if (suatDaHoanTat && !['DA_CHECKIN', 'HOAN_TAT', 'DA_HOAN_TAT'].includes(don.trang_thai)) {
      return {
        hopLe: false,
        status: 400,
        loi: 'Chỉ khách hàng đã điểm danh tham gia và hoàn tất chuyến đi mới có thể đánh giá'
      };
    }
    return {
      hopLe: false,
      status: 400,
      loi: 'Chỉ có thể đánh giá sau khi chuyến đi đã hoàn tất'
    };
  }

  return { hopLe: true };
}

/**
 * Kiem tra dieu kien huy don dat cho:
 * Khong cho phep huy neu don da huy/check-in/hoan tat HOAC suat khoi hanh da khoi hanh/hoan tat.
 */
function kiemTraDieuKienHuyDon(don) {
  if (!don) {
    return { hopLe: false, status: 404, loi: 'Không tìm thấy đơn đặt chỗ' };
  }
  if (don.trang_thai === 'DA_HUY') {
    return { hopLe: false, status: 409, loi: 'Đơn đặt chỗ này đã bị hủy trước đó' };
  }
  if (['HOAN_TAT', 'DA_HOAN_TAT', 'DA_CHECKIN'].includes(don.trang_thai)) {
    return { hopLe: false, status: 409, loi: `Không thể hủy đơn đặt chỗ ở trạng thái ${don.trang_thai}` };
  }
  if (['KHOI_HANH', 'HOAN_TAT', 'DA_HOAN_TAT'].includes(don.trang_thai_suat)) {
    return {
      hopLe: false,
      status: 409,
      loi: 'Không thể hủy đơn vì chuyến đi đã khởi hành hoặc hoàn tất'
    };
  }
  return { hopLe: true };
}

let khoiTaoKhuyenMaiPromise = null;

/**
 * Dam bao bang khuyen_mai va 2 cot ma_khuyen_mai, tien_giam tren dat_cho ton tai
 * ngay ca khi Render PostgreSQL dang chay CSDL da khoi tao tu truoc.
 */
function damBaoCauTrucKhuyenMai() {
  if (!khoiTaoKhuyenMaiPromise) {
    khoiTaoKhuyenMaiPromise = (async () => {
      await truyVan(`
        CREATE TABLE IF NOT EXISTS khuyen_mai (
          id SERIAL PRIMARY KEY,
          ma VARCHAR(50) NOT NULL UNIQUE,
          tieu_de VARCHAR(255) NOT NULL,
          mo_ta TEXT,
          loai_giam VARCHAR(20) NOT NULL CHECK (loai_giam IN ('PHAN_TRAM', 'CO_DINH')),
          gia_tri NUMERIC(12, 2) NOT NULL CHECK (gia_tri > 0),
          giam_toi_da NUMERIC(12, 2) CHECK (giam_toi_da IS NULL OR giam_toi_da >= 0),
          don_toi_thieu NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (don_toi_thieu >= 0),
          so_khach_toi_thieu INT NOT NULL DEFAULT 1 CHECK (so_khach_toi_thieu >= 1),
          gioi_han_luot INT CHECK (gioi_han_luot IS NULL OR gioi_han_luot > 0),
          da_su_dung INT NOT NULL DEFAULT 0 CHECK (da_su_dung >= 0),
          bat_dau_luc TIMESTAMPTZ,
          ket_thuc_luc TIMESTAMPTZ,
          trang_thai VARCHAR(30) NOT NULL DEFAULT 'HOAT_DONG' CHECK (trang_thai IN ('HOAT_DONG', 'TAM_DUNG')),
          tao_luc TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      `);
      await truyVan(
        `CREATE INDEX IF NOT EXISTS idx_khuyen_mai_trang_thai ON khuyen_mai(trang_thai)`
      );
      await truyVan(`ALTER TABLE dat_cho ADD COLUMN IF NOT EXISTS ma_khuyen_mai VARCHAR(50)`);
      await truyVan(
        `ALTER TABLE dat_cho ADD COLUMN IF NOT EXISTS tien_giam NUMERIC(12, 2) NOT NULL DEFAULT 0`
      );

      const demRes = await truyVan('SELECT COUNT(*)::INT AS tong FROM khuyen_mai');
      if (demRes.rows[0].tong === 0) {
        for (const km of KHUYEN_MAI_MAC_DINH) {
          await truyVan(
            `INSERT INTO khuyen_mai (
               ma, tieu_de, mo_ta, loai_giam, gia_tri, giam_toi_da,
               don_toi_thieu, so_khach_toi_thieu, gioi_han_luot, trang_thai
             )
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
             ON CONFLICT (ma) DO NOTHING`,
            [
              km.ma,
              km.tieu_de,
              km.mo_ta,
              km.loai_giam,
              km.gia_tri,
              km.giam_toi_da,
              km.don_toi_thieu,
              km.so_khach_toi_thieu,
              km.gioi_han_luot,
              km.trang_thai
            ]
          );
        }
      }
    })().catch((err) => {
      khoiTaoKhuyenMaiPromise = null;
      throw err;
    });
  }
  return khoiTaoKhuyenMaiPromise;
}

module.exports = {
  KHUYEN_MAI_MAC_DINH,
  chuanHoaMaKhuyenMai,
  dinhDangTienVnd,
  kiemTraMatKhauManh,
  tinhGiamGiaTuKhuyenMai,
  kiemTraCapNhatKhuyenMaiDaDung,
  kiemTraDieuKienDanhGia,
  kiemTraDieuKienHuyDon,
  damBaoCauTrucKhuyenMai
};
