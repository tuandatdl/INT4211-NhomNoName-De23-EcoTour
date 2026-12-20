package com.nhomnoname.ecotouradmin.utils;

import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;

import org.junit.Before;
import org.junit.Test;

/**
 * Unit test JUnit cho ValidateUtil (chay tren JVM, khong can may ao).
 * Bao phu ca thuong, ca bien, ca null/rong va du lieu sai dinh dang.
 */
public class ValidateUtilTest {

    private String emailHopLe;
    private String sdtHopLe;

    @Before
    public void chuanBi() {
        emailHopLe = "admin@ecotour.vn";
        sdtHopLe = "0909123456";
    }

    @Test
    public void email_dungDinhDang_hopLe() {
        assertNull(ValidateUtil.kiemTraEmail(emailHopLe));
        assertNull(ValidateUtil.kiemTraEmail("  " + emailHopLe + "  "));
    }

    @Test
    public void email_rongHoacNull_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraEmail(null));
        assertNotNull(ValidateUtil.kiemTraEmail("   "));
    }

    @Test
    public void email_saiDinhDang_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraEmail("admin@ecotour"));
        assertNotNull(ValidateUtil.kiemTraEmail("khong-co-a-cong.vn"));
    }

    @Test
    public void sdt_dau0VaCong84_hopLe() {
        assertNull(ValidateUtil.kiemTraSoDienThoai(sdtHopLe));
        assertNull(ValidateUtil.kiemTraSoDienThoai("+84909123456"));
        assertNull(ValidateUtil.kiemTraSoDienThoai("0909 123 456"));
    }

    @Test
    public void sdt_saiDoDaiHoacKyTu_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraSoDienThoai("090912345"));
        assertNotNull(ValidateUtil.kiemTraSoDienThoai("1909123456"));
        assertNotNull(ValidateUtil.kiemTraSoDienThoai("09091234AB"));
        assertNotNull(ValidateUtil.kiemTraSoDienThoai(null));
    }

    @Test
    public void matKhau_duDieuKienManh_hopLe() {
        assertNull(ValidateUtil.kiemTraMatKhau("EcoTour@2026"));
        assertNull(ValidateUtil.kiemTraMatKhau("Ab1!xxxx"));
        assertNull(ValidateUtil.kiemTraMatKhauDangNhap("123456"));
    }

    @Test
    public void matKhau_yeuHoacCoKhoangTrang_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraMatKhau("123456"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("Ab1!xxx"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("Eco Tour@1"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("ecotour@2026"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("ECOTOUR@2026"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("EcoTour@abc"));
        assertNotNull(ValidateUtil.kiemTraMatKhau("EcoTour2026"));
        assertNotNull(ValidateUtil.kiemTraMatKhau(""));
        assertNotNull(ValidateUtil.kiemTraMatKhau(null));
    }

    @Test
    public void giaTour_hopLeVaBienMienPhiTreEm_hopLe() {
        assertNull(ValidateUtil.kiemTraGiaTour(650000, 450000));
        assertNull(ValidateUtil.kiemTraGiaTour(500000, 0));
        assertNull(ValidateUtil.kiemTraGiaTour(500000, 500000));
    }

    @Test
    public void giaTour_amHoacTreEmCaoHonNguoiLon_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraGiaTour(0, 0));
        assertNotNull(ValidateUtil.kiemTraGiaTour(-100000, 0));
        assertNotNull(ValidateUtil.kiemTraGiaTour(500000, -1));
        assertNotNull(ValidateUtil.kiemTraGiaTour(500000, 600000));
    }

    @Test
    public void soChoSuat_trongKhoangBien_hopLe() {
        assertNull(ValidateUtil.kiemTraSoChoSuat(1));
        assertNull(ValidateUtil.kiemTraSoChoSuat(25));
        assertNull(ValidateUtil.kiemTraSoChoSuat(200));
    }

    @Test
    public void soChoSuat_ngoaiKhoangBien_baoLoi() {
        assertNotNull(ValidateUtil.kiemTraSoChoSuat(0));
        assertNotNull(ValidateUtil.kiemTraSoChoSuat(-5));
        assertNotNull(ValidateUtil.kiemTraSoChoSuat(201));
    }

    @Test
    public void maKhuyenMai_hopLeVaKhongHopLe_kiemTraDung() {
        assertNull(ValidateUtil.kiemTraMaKhuyenMai("ECOTOUR10"));
        assertNull(ValidateUtil.kiemTraMaKhuyenMai("nhom_4"));
        assertNotNull(ValidateUtil.kiemTraMaKhuyenMai("AB"));
        assertNotNull(ValidateUtil.kiemTraMaKhuyenMai("ECO TOUR"));
        assertNotNull(ValidateUtil.kiemTraMaKhuyenMai(null));
    }
}
