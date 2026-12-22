package com.nhomnoname.ecotouradmin.utils;

import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.util.Locale;
import java.util.Map;

/**
 * Ham tien ich thuan Java phuc vu dinh dang so lieu, nhan bieu do doanh thu
 * va tinh phan tram dong gop tren man hinh BaoCaoChartActivity.
 */
public final class BaoCaoUtil {

    private static final DecimalFormatSymbols VI_SYMBOLS = new DecimalFormatSymbols(new Locale("vi", "VN"));

    private BaoCaoUtil() {
    }

    public static double docSo(Map<String, Object> row, String key) {
        if (row == null || key == null) return 0d;
        Object val = row.get(key);
        if (val instanceof Number) {
            return ((Number) val).doubleValue();
        }
        if (val instanceof String) {
            String s = ((String) val).trim();
            if (s.isEmpty()) return 0d;
            try {
                return Double.parseDouble(s);
            } catch (NumberFormatException ignored) {
                return 0d;
            }
        }
        return 0d;
    }

    public static int docSoNguyen(Map<String, Object> row, String key) {
        return (int) Math.round(docSo(row, key));
    }

    public static String docChuoi(Map<String, Object> row, String key, String macDinh) {
        if (row == null || key == null) return macDinh;
        Object val = row.get(key);
        if (val == null) return macDinh;
        String s = String.valueOf(val).trim();
        return s.isEmpty() ? macDinh : s;
    }

    /** Dinh dang tien VND day du: 12.450.000 đ */
    public static String dinhDangTienDayDu(double soTien) {
        long rounded = Math.round(soTien);
        DecimalFormat df = new DecimalFormat("#,###", VI_SYMBOLS);
        return df.format(rounded) + " đ";
    }

    /** Dinh dang gon de hien thi tren cot bieu do mobile: 12,5 tr / 850k / 0 đ */
    public static String dinhDangTienGon(double soTien) {
        double abs = Math.abs(soTien);
        if (abs < 1d) {
            return "0 đ";
        }
        if (abs >= 1_000_000_000d) {
            DecimalFormat df = new DecimalFormat("0.##", VI_SYMBOLS);
            return df.format(soTien / 1_000_000_000d) + " tỷ";
        }
        if (abs >= 1_000_000d) {
            DecimalFormat df = new DecimalFormat("0.#", VI_SYMBOLS);
            return df.format(soTien / 1_000_000d) + " tr";
        }
        if (abs >= 1_000d) {
            long nghin = Math.round(soTien / 1_000d);
            return nghin + "k";
        }
        return Math.round(soTien) + " đ";
    }

    /** Dinh dang truc gia tri (don vi trieu dong) gon gang cho bieu do. */
    public static String dinhDangTrucTrieu(float trieu) {
        if (trieu <= 0f) return "0";
        if (trieu < 1f) {
            long nghin = Math.round(trieu * 1000f);
            return nghin + "k";
        }
        DecimalFormat df = new DecimalFormat(trieu >= 10f ? "0" : "0.#", VI_SYMBOLS);
        return df.format(trieu) + " tr";
    }

    /** Rut gon ten tour theo ranh gioi tu de hien thi dep tren truc Y bieu do ngang. */
    public static String rutGonTenTour(String tenTour, int maxLen) {
        if (tenTour == null || tenTour.trim().isEmpty()) {
            return "Tour";
        }
        String clean = tenTour.trim().replaceAll("\\s+", " ");
        // Bo tien to lap lai neu qua dai de giu phan ten dac trung
        if (clean.length() > maxLen && clean.toLowerCase(Locale.ROOT).startsWith("tour ")) {
            clean = clean.substring(5).trim();
        }
        if (clean.length() <= maxLen) {
            return clean;
        }
        int cut = clean.lastIndexOf(' ', Math.max(1, maxLen - 1));
        if (cut < maxLen / 2) {
            cut = maxLen - 1;
        }
        return clean.substring(0, cut).trim() + "…";
    }

    /** Chuyen "2026-12" -> "T12/26" de khong bi de chu tren truc X mobile. */
    public static String dinhDangThangNgan(String thangRaw) {
        if (thangRaw == null || thangRaw.trim().isEmpty()) return "--";
        String s = thangRaw.trim();
        String[] parts = s.split("-");
        if (parts.length == 2 && parts[0].length() >= 4) {
            String namNgan = parts[0].substring(2, 4);
            return "T" + parts[1] + "/" + namNgan;
        }
        return s;
    }

    /** Tinh phan tram dong gop doanh thu cua tour trong tong doanh thu. */
    public static double tinhPhanTramDongGop(double doanhThuTour, double tongDoanhThu) {
        if (tongDoanhThu <= 0d || doanhThuTour <= 0d) return 0d;
        double pct = (doanhThuTour * 100.0) / tongDoanhThu;
        return Math.round(pct * 10.0) / 10.0;
    }
}
