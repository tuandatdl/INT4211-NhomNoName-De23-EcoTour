package com.nhomnoname.ecotouradmin.api;

import com.nhomnoname.ecotouradmin.models.DatChoItem;
import java.util.List;
import java.util.Map;
import retrofit2.Call;
import retrofit2.http.Body;
import retrofit2.http.DELETE;
import retrofit2.http.GET;
import retrofit2.http.PATCH;
import retrofit2.http.POST;
import retrofit2.http.PUT;
import retrofit2.http.Path;
import retrofit2.http.Query;

public interface ApiService {
    String TAG = "NhomNoName_Log";

    @POST("auth/dang-nhap")
    Call<Map<String, Object>> dangNhap(@Body Map<String, String> body);

    @PATCH("auth/doi-mat-khau")
    Call<Map<String, Object>> doiMatKhau(@Body Map<String, String> body);

    @GET("dat-cho")
    Call<List<DatChoItem>> layDanhSachDatCho(@Query("suatId") Integer suatId, @Query("trangThai") String trangThai);

    @PATCH("dat-cho/{id}/huy")
    Call<Map<String, Object>> huyDatCho(@Path("id") int id);

    @POST("dat-cho/diem-danh")
    Call<Map<String, Object>> diemDanhTour(@Body Map<String, Object> body);

    @GET("bao-cao/lap-day")
    Call<Map<String, Object>> layBaoCaoLapDay();

    @GET("bao-cao/mua-cao-diem")
    Call<List<Map<String, Object>>> layBaoCaoMuaCaoDiem();

    // =========================================================================
    // API QUẢN TRỊ TOUR & SUẤT KHỞI HÀNH (TV2 phụ trách)
    // =========================================================================

    @GET("quan-ly/tour")
    Call<Map<String, Object>> layDanhSachTourQuanLy(
            @Query("trang_thai") String trangThai,
            @Query("tu_khoa") String tuKhoa
    );

    @GET("quan-ly/tour/{id}")
    Call<Map<String, Object>> layChiTietTour(@Path("id") int tourId);

    @POST("quan-ly/tour")
    Call<Map<String, Object>> themTour(@Body Map<String, Object> body);

    @PUT("quan-ly/tour/{id}")
    Call<Map<String, Object>> capNhatTour(@Path("id") int tourId, @Body Map<String, Object> body);

    @DELETE("quan-ly/tour/{id}")
    Call<Map<String, Object>> xoaTour(@Path("id") int tourId);

    // Tải file ảnh đại diện tour lên máy chủ
    @POST("hinh-anh/upload")
    Call<Map<String, Object>> taiAnhLen(@Body Map<String, Object> body);

    // Lịch trình chi tiết của Tour
    @GET("quan-ly/tour/{id}/lich-trinh")
    Call<Map<String, Object>> layLichTrinhTour(@Path("id") int tourId);

    @POST("quan-ly/tour/{id}/lich-trinh")
    Call<Map<String, Object>> themLichTrinh(@Path("id") int tourId, @Body Map<String, Object> body);

    @PUT("quan-ly/tour/lich-trinh/{id}")
    Call<Map<String, Object>> capNhatLichTrinh(@Path("id") int ltId, @Body Map<String, Object> body);

    @DELETE("quan-ly/tour/lich-trinh/{id}")
    Call<Map<String, Object>> xoaLichTrinh(@Path("id") int ltId);

    // Đánh giá & nhận xét khách hàng theo Tour
    @GET("tour/{id}/danh-gia")
    Call<Map<String, Object>> layDanhGiaTour(@Path("id") int tourId);

    // Suất khởi hành
    @GET("quan-ly/tour/{id}/suat")
    Call<Map<String, Object>> layDanhSachSuatCuaTour(@Path("id") int tourId);

    @POST("quan-ly/tour/{id}/suat")
    Call<Map<String, Object>> themSuatChoTour(@Path("id") int tourId, @Body Map<String, Object> body);

    @PUT("quan-ly/tour/suat/{id}")
    Call<Map<String, Object>> capNhatSuat(@Path("id") int suatId, @Body Map<String, Object> body);

    @DELETE("quan-ly/tour/suat/{id}")
    Call<Map<String, Object>> xoaSuat(@Path("id") int suatId);

    // Danh mục
    @GET("danh-muc/hdv")
    Call<Map<String, Object>> layDanhSachHdv();

    @POST("danh-muc/hdv")
    Call<Map<String, Object>> themHdv(@Body Map<String, Object> body);

    @PUT("danh-muc/hdv/{id}")
    Call<Map<String, Object>> capNhatHdv(@Path("id") int id, @Body Map<String, Object> body);

    @DELETE("danh-muc/hdv/{id}")
    Call<Map<String, Object>> xoaHdv(@Path("id") int id);

    @GET("danh-muc/diem-den")
    Call<Map<String, Object>> layDanhSachDiemDen();

    @POST("danh-muc/diem-den")
    Call<Map<String, Object>> themDiemDen(@Body Map<String, Object> body);

    @PUT("danh-muc/diem-den/{id}")
    Call<Map<String, Object>> capNhatDiemDen(@Path("id") int id, @Body Map<String, Object> body);

    @DELETE("danh-muc/diem-den/{id}")
    Call<Map<String, Object>> xoaDiemDen(@Path("id") int id);

    @GET("danh-muc/dich-vu-kem")
    Call<Map<String, Object>> layDanhSachDichVuKem();

    @POST("danh-muc/dich-vu-kem")
    Call<Map<String, Object>> themDichVuKem(@Body Map<String, Object> body);

    @PUT("danh-muc/dich-vu-kem/{id}")
    Call<Map<String, Object>> capNhatDichVuKem(@Path("id") int id, @Body Map<String, Object> body);

    @DELETE("danh-muc/dich-vu-kem/{id}")
    Call<Map<String, Object>> xoaDichVuKem(@Path("id") int id);

    // Khuyến mãi ưu đãi
    @GET("khuyen-mai/quan-ly")
    Call<Map<String, Object>> layDanhSachKhuyenMaiQuanLy(
            @Query("trang_thai") String trangThai,
            @Query("tu_khoa") String tuKhoa
    );

    @POST("khuyen-mai")
    Call<Map<String, Object>> themKhuyenMai(@Body Map<String, Object> body);

    @PUT("khuyen-mai/{id}")
    Call<Map<String, Object>> capNhatKhuyenMai(@Path("id") int id, @Body Map<String, Object> body);

    @DELETE("khuyen-mai/{id}")
    Call<Map<String, Object>> xoaKhuyenMai(@Path("id") int id);
}
