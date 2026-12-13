package com.nhomnoname.ecotouradmin.models;

import com.google.gson.annotations.SerializedName;

public class DiemDen {
    public int id;
    public String ten;
    @SerializedName("khu_vuc") public String khuVuc;
    @SerializedName("mo_ta") public String moTa;
    @SerializedName("vi_do") public Double viDo;
    @SerializedName("kinh_do") public Double kinhDo;
    @SerializedName("anh_url") public String anhUrl;
}
