package com.nhomnoname.ecotouradmin.models;

import com.google.gson.annotations.SerializedName;

public class LichTrinhItem {
    public int id;
    @SerializedName("tour_id") public int tourId;
    @SerializedName("ngay_thu") public int ngayThu;
    @SerializedName("thu_tu") public int thuTu;
    public String gio;
    @SerializedName("hoat_dong") public String hoatDong;
    @SerializedName("diem_den_id") public Integer diemDenId;
    @SerializedName("ten_diem_den") public String tenDiemDen;
    @SerializedName("khu_vuc") public String khuVuc;
}
