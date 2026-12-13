package com.nhomnoname.ecotouradmin.models;

import com.google.gson.annotations.SerializedName;

public class DichVuKem {
    public int id;
    public String ten;
    public double gia;
    @SerializedName("don_vi") public String donVi;
}
