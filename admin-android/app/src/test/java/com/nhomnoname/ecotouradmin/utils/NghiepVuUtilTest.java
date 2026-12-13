package com.nhomnoname.ecotouradmin.utils;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

/**
 * Unit test JUnit cho NghiepVuUtil (chay tren JVM theo Lab A14).
 * Kiem thu ca thuong, gia tri bien (72h/24h/0h), chia thap phan va nem ngoai le.
 */
public class NghiepVuUtilTest {

    private static final double SAI_SO = 0.001;

    @Test
    public void tinhTienVeGoc_truongHopThuong_tinhDung() {
        double kq = NghiepVuUtil.tinhTienVeGoc(2, 1, 650000, 450000);
        assertEquals(1750000.0, kq, SAI_SO);
    }

    @Test
    public void tinhTienVeGoc_khongCoKhachHoacSoAm_nemNgoaiLe() {
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienVeGoc(0, 0, 650000, 450000));
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienVeGoc(-1, 2, 650000, 450000));
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienVeGoc(1, 0, -50000, 0));
    }

    @Test
    public void tinhTienGiam_phanTramChuaChamTran_tinhDung() {
        // ECOTOUR10: giam 10% tren 1.000.000, tran 150.000 -> 100.000
        double giam = NghiepVuUtil.tinhTienGiam(1000000, "PHAN_TRAM", 10, 150000.0);
        assertEquals(100000.0, giam, SAI_SO);
    }

    @Test
    public void tinhTienGiam_phanTramVuotTran_apDungGiamToiDa() {
        // ECOTOUR10: giam 10% tren 2.500.000 = 250.000, nhung tran 150.000
        double giam = NghiepVuUtil.tinhTienGiam(2500000, "PHAN_TRAM", 10, 150000.0);
        assertEquals(150000.0, giam, SAI_SO);
    }

    @Test
    public void tinhTienGiam_coDinhVuotTongGoc_khongGiamAmTien() {
        double giam = NghiepVuUtil.tinhTienGiam(80000, "CO_DINH", 100000, null);
        assertEquals(80000.0, giam, SAI_SO);
    }

    @Test
    public void tinhTienGiam_duLieuSai_nemNgoaiLe() {
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienGiam(1000000, "PHAN_TRAM", 120, null));
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienGiam(1000000, "LOAI_LA", 10, null));
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienGiam(-1000, "CO_DINH", 500, null));
    }

    @Test
    public void phanTramHoanHuy_cacMocBien72Va24Gio_dungChinhSachBR02() {
        assertEquals(100, NghiepVuUtil.tinhPhanTramHoanHuy(100.0));
        assertEquals(100, NghiepVuUtil.tinhPhanTramHoanHuy(72.0));
        assertEquals(50, NghiepVuUtil.tinhPhanTramHoanHuy(71.99));
        assertEquals(50, NghiepVuUtil.tinhPhanTramHoanHuy(24.0));
        assertEquals(0, NghiepVuUtil.tinhPhanTramHoanHuy(23.99));
        assertEquals(0, NghiepVuUtil.tinhPhanTramHoanHuy(0.0));
    }

    @Test
    public void phanTramHoanHuy_sauGioKhoiHanh_nemNgoaiLe() {
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhPhanTramHoanHuy(-0.5));
    }

    @Test
    public void tinhTienHoan_truongHop50PhanTram_tinhDung() {
        assertEquals(875000.0, NghiepVuUtil.tinhTienHoan(1750000, 48.0), SAI_SO);
        assertEquals(0.0, NghiepVuUtil.tinhTienHoan(1750000, 12.0), SAI_SO);
    }

    @Test
    public void tinhTienHoan_tongTienAm_nemNgoaiLe() {
        assertThrows(IllegalArgumentException.class,
                () -> NghiepVuUtil.tinhTienHoan(-1, 80.0));
    }

    @Test
    public void tiLeLapDay_batLoiChiaSoNguyen_lamTron1ChuSo() {
        // 1 / 3 = 33.333...% -> 33.3 (neu chia nguyen se ra 33.0)
        assertEquals(33.3, NghiepVuUtil.tinhTiLeLapDay(1, 3), SAI_SO);
        assertEquals(66.7, NghiepVuUtil.tinhTiLeLapDay(2, 3), SAI_SO);
    }

    @Test
    public void tiLeLapDay_tongChoBang0HoacVuotMax_khongChiaCho0() {
        assertEquals(0.0, NghiepVuUtil.tinhTiLeLapDay(5, 0), SAI_SO);
        assertEquals(0.0, NghiepVuUtil.tinhTiLeLapDay(0, 20), SAI_SO);
        assertEquals(100.0, NghiepVuUtil.tinhTiLeLapDay(25, 20), SAI_SO);
    }

    @Test
    public void phanQuyen_quanTriVaDieuHanh_dungBR03() {
        assertTrue(NghiepVuUtil.coQuyenQuanTri("QUAN_TRI"));
        assertFalse(NghiepVuUtil.coQuyenQuanTri("DIEU_HANH"));
        assertFalse(NghiepVuUtil.coQuyenQuanTri("KHACH"));
        assertFalse(NghiepVuUtil.coQuyenQuanTri(null));
    }

    @Test
    public void phanQuyenDangNhapAdmin_chanKhachVaNull() {
        assertTrue(NghiepVuUtil.coQuyenDangNhapAdmin("QUAN_TRI"));
        assertTrue(NghiepVuUtil.coQuyenDangNhapAdmin("DIEU_HANH"));
        assertFalse(NghiepVuUtil.coQuyenDangNhapAdmin("KHACH"));
        assertFalse(NghiepVuUtil.coQuyenDangNhapAdmin(""));
        assertFalse(NghiepVuUtil.coQuyenDangNhapAdmin(null));
    }
}
