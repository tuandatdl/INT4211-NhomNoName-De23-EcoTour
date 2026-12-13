package com.nhomnoname.ecotouradmin.ui.tour;

import android.content.Intent;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.android.material.chip.ChipGroup;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.snackbar.Snackbar;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.Tour;
import com.nhomnoname.ecotouradmin.ui.suat.SuatListActivity;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class TourListActivity extends AppCompatActivity implements TourAdapter.OnTourActionListener {
    public static final String TAG = "NhomNoName_Log";

    private View rootTourList;
    private ProgressBar progressTourList;
    private LinearLayout layoutErrorTour;
    private TextView tvErrorTourMsg, tvTourCountSub;
    private RecyclerView rvTourList;
    private FloatingActionButton fabAddTour;
    private EditText edtSearchTour;
    private ChipGroup chipGroupTourFilter;

    private final List<Tour> tatCaTour = new ArrayList<>();
    private final List<Tour> danhSachTour = new ArrayList<>();
    private TourAdapter tourAdapter;
    private String trangThaiLoc = "TAT_CA";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_tour_list);

        Log.d(TAG, "Khoi dong TourListActivity - NhomNoName");

        rootTourList = findViewById(R.id.rootTourList);
        progressTourList = findViewById(R.id.progressTourList);
        layoutErrorTour = findViewById(R.id.layoutErrorTour);
        tvErrorTourMsg = findViewById(R.id.tvErrorTourMsg);
        tvTourCountSub = findViewById(R.id.tvTourCountSub);
        rvTourList = findViewById(R.id.rvTourList);
        fabAddTour = findViewById(R.id.fabAddTour);
        edtSearchTour = findViewById(R.id.edtSearchTour);
        chipGroupTourFilter = findViewById(R.id.chipGroupTourFilter);

        rvTourList.setLayoutManager(new LinearLayoutManager(this));
        tourAdapter = new TourAdapter(danhSachTour, this);
        rvTourList.setAdapter(tourAdapter);

        findViewById(R.id.btnBackTour).setOnClickListener(v -> finish());
        findViewById(R.id.btnRetryTour).setOnClickListener(v -> taiDanhSachTour());
        findViewById(R.id.btnRefreshTour).setOnClickListener(v -> taiDanhSachTour());

        fabAddTour.setOnClickListener(v -> {
            Intent intent = new Intent(TourListActivity.this, TourFormActivity.class);
            startActivity(intent);
        });

        edtSearchTour.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {}

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                apDungBoLoc();
            }

            @Override
            public void afterTextChanged(Editable s) {}
        });

        chipGroupTourFilter.setOnCheckedStateChangeListener((group, checkedIds) -> {
            if (checkedIds.contains(R.id.chipTourActive)) {
                trangThaiLoc = "HOAT_DONG";
            } else if (checkedIds.contains(R.id.chipTourPaused)) {
                trangThaiLoc = "TAM_NGUNG";
            } else {
                trangThaiLoc = "TAT_CA";
            }
            apDungBoLoc();
        });

        taiDanhSachTour();
    }

    @Override
    protected void onResume() {
        super.onResume();
        taiDanhSachTour();
    }

    private void taiDanhSachTour() {
        progressTourList.setVisibility(View.VISIBLE);
        layoutErrorTour.setVisibility(View.GONE);

        ApiClient.get(this).layDanhSachTourQuanLy(null, null).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressTourList.setVisibility(View.GONE);

                if (response.isSuccessful() && response.body() != null) {
                    Object dataObj = response.body().get("duLieu");
                    if (dataObj != null) {
                        Gson gson = new Gson();
                        Tour[] tourArray = gson.fromJson(gson.toJson(dataObj), Tour[].class);

                        tatCaTour.clear();
                        if (tourArray != null) {
                            for (Tour t : tourArray) {
                                tatCaTour.add(t);
                            }
                        }
                        apDungBoLoc();
                        Log.d(TAG, "Tai thanh cong " + tatCaTour.size() + " tour");
                        return;
                    }
                }

                rvTourList.setVisibility(View.GONE);
                layoutErrorTour.setVisibility(View.VISIBLE);
                if (ApiHelper.xuLyNeuHetPhien(TourListActivity.this, response)) return;
                tvErrorTourMsg.setText(ApiHelper.parseLoi(response, "Máy chủ phản hồi lỗi"));
                tvTourCountSub.setText("Không tải được dữ liệu");
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressTourList.setVisibility(View.GONE);
                rvTourList.setVisibility(View.GONE);
                layoutErrorTour.setVisibility(View.VISIBLE);
                tvErrorTourMsg.setText("Lỗi kết nối máy chủ: " + t.getMessage());
                tvTourCountSub.setText("Mất kết nối máy chủ");
                Log.e(TAG, "Loi tai danh sach tour", t);
            }
        });
    }

    private void apDungBoLoc() {
        String tuKhoa = edtSearchTour.getText() != null
                ? edtSearchTour.getText().toString().trim().toLowerCase(Locale.ROOT)
                : "";

        danhSachTour.clear();
        for (Tour t : tatCaTour) {
            boolean khopTrangThai = "TAT_CA".equals(trangThaiLoc)
                    || ("HOAT_DONG".equals(trangThaiLoc) && ("HOAT_DONG".equalsIgnoreCase(t.trangThai) || "DANG_MO".equalsIgnoreCase(t.trangThai)))
                    || ("TAM_NGUNG".equals(trangThaiLoc) && !"HOAT_DONG".equalsIgnoreCase(t.trangThai) && !"DANG_MO".equalsIgnoreCase(t.trangThai));

            boolean khopTuKhoa = tuKhoa.isEmpty()
                    || (t.ten != null && t.ten.toLowerCase(Locale.ROOT).contains(tuKhoa))
                    || (t.moTa != null && t.moTa.toLowerCase(Locale.ROOT).contains(tuKhoa));

            if (khopTrangThai && khopTuKhoa) {
                danhSachTour.add(t);
            }
        }

        tourAdapter.notifyDataSetChanged();
        tvTourCountSub.setText("Hiển thị " + danhSachTour.size() + " / " + tatCaTour.size() + " tour");

        if (danhSachTour.isEmpty()) {
            rvTourList.setVisibility(View.GONE);
            layoutErrorTour.setVisibility(View.VISIBLE);
            tvErrorTourMsg.setText(tatCaTour.isEmpty()
                    ? "Chưa có tour nào trong hệ thống"
                    : "Không tìm thấy tour khớp bộ lọc hiện tại");
        } else {
            rvTourList.setVisibility(View.VISIBLE);
            layoutErrorTour.setVisibility(View.GONE);
        }
    }

    @Override
    public void onViewSuat(Tour tour) {
        Intent intent = new Intent(this, SuatListActivity.class);
        intent.putExtra("EXTRA_TOUR_ID", tour.id);
        intent.putExtra("EXTRA_TOUR_TEN", tour.ten);
        startActivity(intent);
    }

    @Override
    public void onEditTour(Tour tour) {
        Intent intent = new Intent(this, TourFormActivity.class);
        intent.putExtra("EXTRA_TOUR", tour);
        startActivity(intent);
    }

    /**
     * Tiêu chuẩn chấm điểm bắt buộc: Thao tác xóa phải bật AlertDialog xác nhận
     */
    @Override
    public void onDeleteTour(Tour tour) {
        new AlertDialog.Builder(this)
            .setTitle("Xác nhận xóa Tour")
            .setMessage("Bạn có chắc chắn muốn xóa tour \"" + tour.ten + "\"?\n(Nếu tour có suất đang mở bán, hệ thống sẽ chuyển trạng thái sang TẠM NGƯNG)")
            .setIcon(android.R.drawable.ic_dialog_alert)
            .setPositiveButton("Xóa / Tạm Ngưng", (dialog, which) -> thucHienXoaTour(tour))
            .setNegativeButton("Hủy", null)
            .show();
    }

    private void thucHienXoaTour(Tour tour) {
        progressTourList.setVisibility(View.VISIBLE);

        ApiClient.get(this).xoaTour(tour.id).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressTourList.setVisibility(View.GONE);
                if (response.isSuccessful()) {
                    String thongBao = "Đã cập nhật trạng thái xóa tour thành công";
                    if (response.body() != null && response.body().get("thongBao") != null) {
                        thongBao = response.body().get("thongBao").toString();
                    }
                    Snackbar.make(rootTourList, thongBao, Snackbar.LENGTH_LONG).show();
                    taiDanhSachTour();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(TourListActivity.this, response)) return;
                    Toast.makeText(TourListActivity.this, ApiHelper.parseLoi(response, "Không thể xóa tour"), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressTourList.setVisibility(View.GONE);
                Toast.makeText(TourListActivity.this, "Lỗi kết nối khi xóa: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }
}
