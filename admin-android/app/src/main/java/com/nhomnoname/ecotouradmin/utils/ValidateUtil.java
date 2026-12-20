package com.nhomnoname.ecotouradmin.utils;

import java.util.regex.Pattern;

/**
 * Lop LOGIC THUAN (khong import thanh phan Android) de kiem tra du lieu nhap
 * va chay unit test JUnit nhanh tren JVM theo chuan Lab A14.
 *
 * Tra ve chuoi thong bao loi tieng Viet, hoac null neu du lieu hop le.
 */
public final class ValidateUtil {

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private static final Pattern SDT_VN_PATTERN =
            Pattern.compile("^(0|\\+84)[0-9]{9}$");

    private ValidateUtil() {
    }

    /** Kiem tra email bat buoc. */
    public static String kiemTraEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return "Vui long nhap email";
        }
        String s = email.trim();
        if (s.length() > 150) {
            return "Email toi da 150 ky tu";
        }
        if (!EMAIL_PATTERN.matcher(s).matches()) {
            return "Email khong dung dinh dang";
        }
        return null;
    }

    /** Kiem tra so dien thoai Viet Nam (bat buoc). */
    public static String kiemTraSoDienThoai(String sdt) {
        if (sdt == null || sdt.trim().isEmpty()) {
            return "Vui long nhap so dien thoai";
        }
        String s = sdt.trim().replaceAll("[\\s.-]", "");
        if (!SDT_VN_PATTERN.matcher(s).matches()) {
            return "So dien thoai phai bat dau bang 0 hoac +84 va du 10 chu so";
        }
        return null;
    }

    /** Kiem tra mat khau manh (>= 8 ky tu, chu hoa, chu thuong, so, ky tu dac biet, khong khoang trang). */
    public static String kiemTraMatKhau(String matKhau) {
        if (matKhau == null || matKhau.isEmpty()) {
            return "Vui long nhap mat khau";
        }
        if (matKhau.length() < 8) {
            return "Mat khau phai co it nhat 8 ky tu";
        }
        if (matKhau.matches(".*\\s.*")) {
            return "Mat khau khong duoc chua khoang trang";
        }
        if (!matKhau.matches(".*[A-Z].*")) {
            return "Mat khau phai chua it nhat 1 chu in hoa (A-Z)";
        }
        if (!matKhau.matches(".*[a-z].*")) {
            return "Mat khau phai chua it nhat 1 chu thuong (a-z)";
        }
        if (!matKhau.matches(".*[0-9].*")) {
            return "Mat khau phai chua it nhat 1 chu so (0-9)";
        }
        if (!matKhau.matches(".*[^A-Za-z0-9\\s].*")) {
            return "Mat khau phai chua it nhat 1 ky tu dac biet (VD: @, #, $, !)";
        }
        return null;
    }

    /** Kiem tra mat khau dang nhap co ban (tuong thich tai khoan seed 123456). */
    public static String kiemTraMatKhauDangNhap(String matKhau) {
        if (matKhau == null || matKhau.isEmpty()) {
            return "Vui long nhap mat khau";
        }
        return null;
    }

    /** Kiem tra gia ve nguoi lon va tre em cho Tour. */
    public static String kiemTraGiaTour(double giaNguoiLon, double giaTreEm) {
        if (giaNguoiLon <= 0) {
            return "Gia nguoi lon phai lon hon 0";
        }
        if (giaTreEm < 0) {
            return "Gia tre em khong duoc am";
        }
        if (giaTreEm > giaNguoiLon) {
            return "Gia tre em khong duoc cao hon gia nguoi lon";
        }
        return null;
    }

    /** Kiem tra so cho toi da cua mot suat khoi hanh (1..200). */
    public static String kiemTraSoChoSuat(int soCho) {
        if (soCho <= 0) {
            return "So cho phai lon hon 0";
        }
        if (soCho > 200) {
            return "So cho toi da la 200 khach moi suat";
        }
        return null;
    }

    /** Kiem tra ma khuyen mai (3..30 ky tu chu hoa / so / gach). */
    public static String kiemTraMaKhuyenMai(String ma) {
        if (ma == null || ma.trim().isEmpty()) {
            return "Vui long nhap ma khuyen mai";
        }
        String s = ma.trim().toUpperCase();
        if (s.length() < 3 || s.length() > 30) {
            return "Ma khuyen mai phai tu 3 den 30 ky tu";
        }
        if (!s.matches("^[A-Z0-9_-]+$")) {
            return "Ma khuyen mai chi gom chu khong dau, so, gach ngang hoac gach duoi";
        }
        return null;
    }
}
