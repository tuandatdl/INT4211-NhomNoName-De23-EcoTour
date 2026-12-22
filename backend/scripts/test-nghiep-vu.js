const test = require('node:test');
const assert = require('node:assert/strict');
const {
  kiemTraMatKhauManh,
  tinhGiamGiaTuKhuyenMai,
  kiemTraCapNhatKhuyenMaiDaDung,
  kiemTraDieuKienDanhGia,
  kiemTraDieuKienHuyDon,
  KHUYEN_MAI_MAC_DINH
} = require('../src/utils/nghiepVu');

test('Tinh giam gia phan tram co muc tran toi da', () => {
  const eco10 = KHUYEN_MAI_MAC_DINH.find((k) => k.ma === 'ECOTOUR10');
  const kq1 = tinhGiamGiaTuKhuyenMai(eco10, { tongGoc: 1000000, tongKhach: 2 });
  assert.equal(kq1.tienGiam, 100000);
  assert.equal(kq1.tongSauGiam, 900000);

  const kq2 = tinhGiamGiaTuKhuyenMai(eco10, { tongGoc: 3000000, tongKhach: 4 });
  assert.equal(kq2.tienGiam, 150000);
  assert.equal(kq2.tongSauGiam, 2850000);
});

test('Kiem tra dieu kien don toi thieu va so khach toi thieu', () => {
  const xanh50 = KHUYEN_MAI_MAC_DINH.find((k) => k.ma === 'XANH50');
  assert.throws(
    () => tinhGiamGiaTuKhuyenMai(xanh50, { tongGoc: 350000, tongKhach: 1 }),
    /400\.000đ/
  );
  assert.equal(
    tinhGiamGiaTuKhuyenMai(xanh50, { tongGoc: 400000, tongKhach: 1 }).tienGiam,
    50000
  );

  const nhom4 = KHUYEN_MAI_MAC_DINH.find((k) => k.ma === 'NHOM4');
  assert.throws(
    () => tinhGiamGiaTuKhuyenMai(nhom4, { tongGoc: 2000000, tongKhach: 3 }),
    /4 khách/
  );
  assert.equal(
    tinhGiamGiaTuKhuyenMai(nhom4, { tongGoc: 2000000, tongKhach: 4 }).tienGiam,
    100000
  );
});

test('Tu choi ma khuyen mai tam dung, het luot hoac het han', () => {
  assert.throws(
    () =>
      tinhGiamGiaTuKhuyenMai(
        { ma: 'PAUSE', loai_giam: 'CO_DINH', gia_tri: 50000, trang_thai: 'TAM_DUNG' },
        { tongGoc: 500000, tongKhach: 2 }
      ),
    /tạm ngưng/
  );
  assert.throws(
    () =>
      tinhGiamGiaTuKhuyenMai(
        {
          ma: 'LIMIT1',
          loai_giam: 'CO_DINH',
          gia_tri: 50000,
          trang_thai: 'HOAT_DONG',
          gioi_han_luot: 5,
          da_su_dung: 5
        },
        { tongGoc: 500000, tongKhach: 2 }
      ),
    /hết lượt/
  );
  assert.throws(
    () =>
      tinhGiamGiaTuKhuyenMai(
        {
          ma: 'EXPIRED',
          loai_giam: 'CO_DINH',
          gia_tri: 50000,
          trang_thai: 'HOAT_DONG',
          ket_thuc_luc: '2025-01-01T00:00:00Z'
        },
        { tongGoc: 500000, tongKhach: 2, now: new Date('2026-01-01T00:00:00Z') }
      ),
    /hết hạn/
  );
});

test('Siet dieu kien danh gia chi cho phep sau khi chuyen di da HOAN_TAT', () => {
  // Khong ton tai -> 404
  assert.equal(kiemTraDieuKienDanhGia(null, 10).status, 404);

  // Khong phai chu don -> 403
  assert.equal(
    kiemTraDieuKienDanhGia({ khach_id: 99, trang_thai: 'HOAN_TAT', trang_thai_suat: 'HOAN_TAT' }, 10)
      .status,
    403
  );

  // Don da huy -> 400
  assert.equal(
    kiemTraDieuKienDanhGia({ khach_id: 10, trang_thai: 'DA_HUY', trang_thai_suat: 'HOAN_TAT' }, 10)
      .status,
    400
  );

  // Don moi dat / da xac nhan chua hoan tat -> 400
  const chuaCheckIn = kiemTraDieuKienDanhGia(
    { khach_id: 10, trang_thai: 'DA_XAC_NHAN', trang_thai_suat: 'MO_BAN' },
    10
  );
  assert.equal(chuaCheckIn.hopLe, false);
  assert.equal(chuaCheckIn.status, 400);

  // Moi check-in len xe nhung chuyen di CHUA hoan tat -> 400 (chan danh gia som)
  const moiCheckIn = kiemTraDieuKienDanhGia(
    { khach_id: 10, trang_thai: 'DA_CHECKIN', trang_thai_suat: 'KHOI_HANH' },
    10
  );
  assert.equal(moiCheckIn.hopLe, false);
  assert.equal(moiCheckIn.status, 400);

  // Suat da hoan tat nhung khach KHONG check-in (vang mat) -> 400
  const vangMat = kiemTraDieuKienDanhGia(
    { khach_id: 10, trang_thai: 'DA_XAC_NHAN', trang_thai_suat: 'HOAN_TAT' },
    10
  );
  assert.equal(vangMat.hopLe, false);
  assert.equal(vangMat.status, 400);

  // Suat dang KHOI_HANH -> chan danh gia du don tung la HOAN_TAT hay DA_CHECKIN
  assert.equal(
    kiemTraDieuKienDanhGia({ khach_id: 10, trang_thai: 'HOAN_TAT', trang_thai_suat: 'KHOI_HANH' }, 10)
      .hopLe,
    false
  );

  // Da check-in va suat da hoan tat -> hop le
  assert.equal(
    kiemTraDieuKienDanhGia({ khach_id: 10, trang_thai: 'DA_CHECKIN', trang_thai_suat: 'HOAN_TAT' }, 10)
      .hopLe,
    true
  );

  // Don da dong bo sang HOAN_TAT -> hop le
  assert.equal(
    kiemTraDieuKienDanhGia({ khach_id: 10, trang_thai: 'HOAN_TAT', trang_thai_suat: 'HOAN_TAT' }, 10)
      .hopLe,
    true
  );

  // Da danh gia roi -> 409 chan gui trung lap
  const daDanhGia = kiemTraDieuKienDanhGia(
    { khach_id: 10, trang_thai: 'HOAN_TAT', trang_thai_suat: 'HOAN_TAT' },
    10,
    { daDanhGia: true }
  );
  assert.equal(daDanhGia.hopLe, false);
  assert.equal(daDanhGia.status, 409);
});

test('Chan huy don khi suat khoi hanh da khoi hanh hoac hoan tat', () => {
  assert.equal(kiemTraDieuKienHuyDon(null).status, 404);
  assert.equal(
    kiemTraDieuKienHuyDon({ trang_thai: 'DA_HUY', trang_thai_suat: 'MO_BAN' }).status,
    409
  );
  assert.equal(
    kiemTraDieuKienHuyDon({ trang_thai: 'DA_CHECKIN', trang_thai_suat: 'KHOI_HANH' }).status,
    409
  );
  assert.equal(
    kiemTraDieuKienHuyDon({ trang_thai: 'DA_XAC_NHAN', trang_thai_suat: 'KHOI_HANH' }).hopLe,
    false
  );
  assert.equal(
    kiemTraDieuKienHuyDon({ trang_thai: 'DA_DAT', trang_thai_suat: 'HOAN_TAT' }).hopLe,
    false
  );
  assert.equal(
    kiemTraDieuKienHuyDon({ trang_thai: 'DA_XAC_NHAN', trang_thai_suat: 'MO_BAN' }).hopLe,
    true
  );
});

test('Kiem tra rule mat khau manh (>=8 ky tu, hoa/thuong/so/ky tu dac biet, khong khoang trang)', () => {
  assert.equal(kiemTraMatKhauManh('EcoTour@2026'), null);
  assert.equal(kiemTraMatKhauManh('Ab1!xxxx'), null);

  assert.match(kiemTraMatKhauManh('123456'), /8 ký tự/);
  assert.match(kiemTraMatKhauManh('Ab1!xxx'), /8 ký tự/);
  assert.match(kiemTraMatKhauManh('Eco Tour@1'), /khoảng trắng/);
  assert.match(kiemTraMatKhauManh('ecotour@2026'), /in hoa/);
  assert.match(kiemTraMatKhauManh('ECOTOUR@2026'), /chữ thường/);
  assert.match(kiemTraMatKhauManh('EcoTour@abc'), /chữ số/);
  assert.match(kiemTraMatKhauManh('EcoTour2026'), /ký tự đặc biệt/);
});

test('Chan sua gia va dieu kien giam cua voucher da duoc su dung', () => {
  const cu = {
    ma: 'ECOTOUR10',
    loai_giam: 'PHAN_TRAM',
    gia_tri: 10,
    giam_toi_da: 150000,
    don_toi_thieu: 0,
    so_khach_toi_thieu: 1,
    da_su_dung: 3
  };

  // Doi gia tri giam -> chan 409
  const suaGia = kiemTraCapNhatKhuyenMaiDaDung(cu, {
    ma: 'ECOTOUR10',
    loaiGiam: 'PHAN_TRAM',
    giaTri: 20,
    giamToiDa: 150000,
    donToiThieu: 0,
    soKhachToiThieu: 1,
    gioiHanLuot: 200
  });
  assert.equal(suaGia.hopLe, false);
  assert.equal(suaGia.status, 409);

  // Doi loai giam -> chan 409
  assert.equal(
    kiemTraCapNhatKhuyenMaiDaDung(cu, {
      ma: 'ECOTOUR10',
      loaiGiam: 'CO_DINH',
      giaTri: 10,
      giamToiDa: null,
      donToiThieu: 0,
      soKhachToiThieu: 1,
      gioiHanLuot: 200
    }).status,
    409
  );

  // Giam gioi han luot < da_su_dung -> chan 409
  assert.equal(
    kiemTraCapNhatKhuyenMaiDaDung(cu, {
      ma: 'ECOTOUR10',
      loaiGiam: 'PHAN_TRAM',
      giaTri: 10,
      giamToiDa: 150000,
      donToiThieu: 0,
      soKhachToiThieu: 1,
      gioiHanLuot: 2
    }).status,
    409
  );

  // Chi doi trang thai / mo ta / tang gioi han luot -> hop le
  assert.equal(
    kiemTraCapNhatKhuyenMaiDaDung(cu, {
      ma: 'ECOTOUR10',
      loaiGiam: 'PHAN_TRAM',
      giaTri: 10,
      giamToiDa: 150000,
      donToiThieu: 0,
      soKhachToiThieu: 1,
      gioiHanLuot: 300
    }).hopLe,
    true
  );

  // Voucher chua dung (da_su_dung = 0, soDon = 0) -> cho sua gia binh thuong
  assert.equal(
    kiemTraCapNhatKhuyenMaiDaDung(
      { ...cu, da_su_dung: 0 },
      {
        ma: 'ECOTOUR10',
        loaiGiam: 'PHAN_TRAM',
        giaTri: 25,
        giamToiDa: 200000,
        donToiThieu: 500000,
        soKhachToiThieu: 2,
        gioiHanLuot: 50
      },
      0
    ).hopLe,
    true
  );
});
