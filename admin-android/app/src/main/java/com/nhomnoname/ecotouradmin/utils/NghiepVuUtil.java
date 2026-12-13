package com.nhomnoname.ecotouradmin.utils;

/**
 * Lop LOGIC THUAN (khong import Android) chua cac quy tac nghiep vu cot loi De 23:
 * tinh gia ve, giam gia voucher, chinh sach hoan tien huy tour (BR-02),
 * ty le lap day suat khoi hanh va kiem tra phan quyen (BR-03).
 */
public final class NghiepVuUtil {

    private NghiepVuUtil() {
    }

    /**
     * Tinh tong tien ve goc cho doan khach.
     */
    public static double tinhTienVeGoc(
            int soNguoiLon,
            int soTreEm,
            double giaNguoiLon,
            double giaTreEm
    ) {
        if (soNguoiLon < 0 || soTreEm < 0) {
            throw new IllegalArgumentException("So luong khach khong duoc am");
        }
        if (soNguoiLon + soTreEm <= 0) {
            throw new IllegalArgumentException("Doan phai co it nhat 1 hanh khach");
        }
        if (giaNguoiLon < 0 || giaTreEm < 0) {
            throw new IllegalArgumentException("Gia ve khong duoc am");
        }
        return soNguoiLon * giaNguoiLon + soTreEm * giaTreEm;
    }

    /**
     * Tinh so tien duoc giam tu ma khuyen mai (PHAN_TRAM co tran giamToiDa, hoac CO_DINH/SO_TIEN).
     */
    public static double tinhTienGiam(
            double tongGoc,
            String loaiGiam,
            double giaTri,
            Double giamToiDa
    ) {
        if (tongGoc < 0 || giaTri < 0) {
            throw new IllegalArgumentException("Tong tien va gia tri giam khong duoc am");
        }
        if (tongGoc == 0 || loaiGiam == null) {
            return 0;
        }
        String loai = loaiGiam.trim().toUpperCase();
        double giam;
        if ("PHAN_TRAM".equals(loai)) {
            if (giaTri > 100) {
                throw new IllegalArgumentException("Phan tram giam khong duoc vuot qua 100%");
            }
            giam = Math.round(tongGoc * giaTri / 100.0);
            if (giamToiDa != null && giamToiDa > 0 && giam > giamToiDa) {
                giam = giamToiDa;
            }
        } else if ("CO_DINH".equals(loai) || "SO_TIEN".equals(loai)) {
            giam = giaTri;
        } else {
            throw new IllegalArgumentException("Loai giam gia khong hop le: " + loaiGiam);
        }
        return Math.min(giam, tongGoc);
    }

    /**
     * Quy tac BR-02: Phan tram hoan tien khi huy tour theo so gio truoc khoi hanh.
     * >= 72h: 100%, 24h..duoi 72h: 50%, duoi 24h: 0%.
     */
    public static int tinhPhanTramHoanHuy(double soGioTruocKhoiHanh) {
        if (soGioTruocKhoiHanh < 0) {
            throw new IllegalArgumentException("Suat khoi hanh da qua gio xuat phat");
        }
        if (soGioTruocKhoiHanh >= 72.0) {
            return 100;
        }
        if (soGioTruocKhoiHanh >= 24.0) {
            return 50;
        }
        return 0;
    }

    /**
     * Tinh so tien hoan thuc te khi huy don dat cho.
     */
    public static double tinhTienHoan(double tongTien, double soGioTruocKhoiHanh) {
        if (tongTien < 0) {
            throw new IllegalArgumentException("Tong tien khong duoc am");
        }
        int phanTram = tinhPhanTramHoanHuy(soGioTruocKhoiHanh);
        return Math.round(tongTien * phanTram / 100.0);
    }

    /**
     * Tinh ty le lap day suat khoi hanh (%), lam tron 1 chu so thap phan.
     * Dung 100.0 de tranh loi chia so nguyen (Lab A14).
     */
    public static double tinhTiLeLapDay(int soChoDaDat, int tongSoCho) {
        if (tongSoCho <= 0 || soChoDaDat <= 0) {
            return 0.0;
        }
        int daDatHopLe = Math.min(soChoDaDat, tongSoCho);
        double tiLe = daDatHopLe * 100.0 / tongSoCho;
        return Math.round(tiLe * 10.0) / 10.0;
    }

    /** Quy tac BR-03: Chi QUAN_TRI co quyen them/sua/xoa danh muc & huy don. */
    public static boolean coQuyenQuanTri(String vaiTro) {
        return vaiTro != null && "QUAN_TRI".equalsIgnoreCase(vaiTro.trim());
    }

    /** Quy tac BR-03: QUAN_TRI va DIEU_HANH duoc phep dang nhap App Admin. */
    public static boolean coQuyenDangNhapAdmin(String vaiTro) {
        if (vaiTro == null) {
            return false;
        }
        String r = vaiTro.trim().toUpperCase();
        return "QUAN_TRI".equals(r) || "DIEU_HANH".equals(r);
    }
}
