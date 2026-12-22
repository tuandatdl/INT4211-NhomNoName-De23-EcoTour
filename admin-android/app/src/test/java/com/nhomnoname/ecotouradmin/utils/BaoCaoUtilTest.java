package com.nhomnoname.ecotouradmin.utils;

import org.junit.Test;
import java.util.HashMap;
import java.util.Map;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

public class BaoCaoUtilTest {

    @Test
    public void testDocSoTuChuoiVaNumber() {
        Map<String, Object> row = new HashMap<>();
        row.put("doanh_thu", "12450000.00");
        row.put("tong_suat", 4.0);
        row.put("rong", "");

        assertEquals(12450000.0, BaoCaoUtil.docSo(row, "doanh_thu"), 0.01);
        assertEquals(4, BaoCaoUtil.docSoNguyen(row, "tong_suat"));
        assertEquals(0.0, BaoCaoUtil.docSo(row, "rong"), 0.01);
        assertEquals(0.0, BaoCaoUtil.docSo(row, "khong_ton_tai"), 0.01);
    }

    @Test
    public void testDinhDangTienGon() {
        assertEquals("0 đ", BaoCaoUtil.dinhDangTienGon(0));
        assertEquals("650k", BaoCaoUtil.dinhDangTienGon(650000));
        assertTrue(BaoCaoUtil.dinhDangTienGon(12500000).contains("12"));
        assertTrue(BaoCaoUtil.dinhDangTienGon(12500000).endsWith("tr"));
        assertTrue(BaoCaoUtil.dinhDangTienGon(1500000000d).endsWith("tỷ"));
    }

    @Test
    public void testRutGonTenTourVaDinhDangThang() {
        String ngan = BaoCaoUtil.rutGonTenTour("Tour Khám Phá Rừng Ngập Mặn Cần Giờ Đảo Khỉ", 22);
        assertTrue(ngan.length() <= 23);
        assertTrue(ngan.endsWith("…"));
        assertEquals("T12/26", BaoCaoUtil.dinhDangThangNgan("2026-12"));
        assertEquals(25.0, BaoCaoUtil.tinhPhanTramDongGop(2500000, 10000000), 0.01);
    }
}
