package com.nhomnoname.ecotouradmin.models;

import com.google.gson.annotations.SerializedName;

public class KhuyenMai {
    public static final String TAG = "NhomNoName_Log";

    public int id;
    public String ma;
    @SerializedName("tieu_de") public String tieuDe;
    @SerializedName("mo_ta") public String moTa;
    @SerializedName("loai_giam") public String loaiGiam;
    @SerializedName("gia_tri") public double giaTri;
    @SerializedName("giam_toi_da") public Double giamToiDa;
    @SerializedName("don_toi_thieu") public double donToiThieu;
    @SerializedName("so_khach_toi_thieu") public int soKhachToiThieu;
    @SerializedName("gioi_han_luot") public Integer gioiHanLuot;
    @SerializedName("da_su_dung") public int daSuDung;
    @SerializedName("bat_dau_luc") public String batDauLuc;
    @SerializedName("ket_thuc_luc") public String ketThucLuc;
    @SerializedName("trang_thai") public String trangThai;
}
