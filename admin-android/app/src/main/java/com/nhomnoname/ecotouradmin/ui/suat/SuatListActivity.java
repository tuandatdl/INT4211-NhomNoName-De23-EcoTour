package com.nhomnoname.ecotouradmin.ui.suat;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.snackbar.Snackbar;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.SuatKhoiHanh;
import com.nhomnoname.ecotouradmin.models.Tour;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class SuatListActivity extends AppCompatActivity implements SuatAdapter.OnSuatActionListener {
    public static final String TAG = "NhomNoName_Log";

    private View rootSuatList;
    private TextView tvHeaderSuat, tvSuatCountSub;
    private ProgressBar progressSuatList;
    private LinearLayout layoutErrorSuat;
    private TextView tvErrorSuatMsg;
    private RecyclerView rvSuatList;
    private FloatingActionButton fabAddSuat;
    private Spinner spnChonTourSuat;

    private int tourId = 1;
    private String tenTour = "";
    private final List<SuatKhoiHanh> danhSachSuat = new ArrayList<>();
    private final List<Tour> danhSachTour = new ArrayList<>();
    private final List<String> tenTourSpinner = new ArrayList<>();
    private ArrayAdapter<String> tourSpinnerAdapter;
    private SuatAdapter suatAdapter;
    private boolean dangKhoiTaoSpinner = true;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_suat_list);

        tourId = getIntent().getIntExtra("EXTRA_TOUR_ID", 1);
        tenTour = getIntent().getStringExtra("EXTRA_TOUR_TEN");
        if (tenTour == null) tenTour = "Tour #" + tourId;

        Log.d(TAG, "Khoi dong SuatListActivity cho Tour ID=" + tourId + " - NhomNoName");

        rootSuatList = findViewById(R.id.rootSuatList);
        tvHeaderSuat = findViewById(R.id.tvHeaderSuat);
        tvSuatCountSub = findViewById(R.id.tvSuatCountSub);
        progressSuatList = findViewById(R.id.progressSuatList);
        layoutErrorSuat = findViewById(R.id.layoutErrorSuat);
        tvErrorSuatMsg = findViewById(R.id.tvErrorSuatMsg);
        rvSuatList = findViewById(R.id.rvSuatList);
        fabAddSuat = findViewById(R.id.fabAddSuat);
        spnChonTourSuat = findViewById(R.id.spnChonTourSuat);

        tvHeaderSuat.setText("Suất: " + tenTour);

        rvSuatList.setLayoutManager(new LinearLayoutManager(this));
        suatAdapter = new SuatAdapter(danhSachSuat, this);
        rvSuatList.setAdapter(suatAdapter);

        tenTourSpinner.add(tenTour);
        tourSpinnerAdapter = new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, tenTourSpinner);
        spnChonTourSuat.setAdapter(tourSpinnerAdapter);

        spnChonTourSuat.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int position, long id) {
                if (dangKhoiTaoSpinner) {
                    dangKhoiTaoSpinner = false;
                    return;
                }
                if (position >= 0 && position < danhSachTour.size()) {
                    Tour selected = danhSachTour.get(position);
                    if (selected.id != tourId) {
                        tourId = selected.id;
                        tenTour = selected.ten;
                        tvHeaderSuat.setText("Suất: " + tenTour);
                        taiDanhSachSuat();
                    }
                }
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) {}
        });

        findViewById(R.id.btnBackSuat).setOnClickListener(v -> finish());
        findViewById(R.id.btnRetrySuat).setOnClickListener(v -> taiDanhSachSuat());
        findViewById(R.id.btnRefreshSuat).setOnClickListener(v -> taiDanhSachSuat());

        fabAddSuat.setOnClickListener(v -> {
            Intent intent = new Intent(SuatListActivity.this, SuatFormActivity.class);
            intent.putExtra("EXTRA_TOUR_ID", tourId);
            intent.putExtra("EXTRA_TOUR_TEN", tenTour);
            startActivity(intent);
        });

        taiDanhSachTourChoSpinner();
        taiDanhSachSuat();
    }

    @Override
    protected void onResume() {
        super.onResume();
        taiDanhSachSuat();
    }

    private void taiDanhSachTourChoSpinner() {
        ApiClient.get(this).layDanhSachTourQuanLy(null, null).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                if (response.isSuccessful() && response.body() != null && response.body().get("duLieu") != null) {
                    Gson gson = new Gson();
                    Tour[] tours = gson.fromJson(gson.toJson(response.body().get("duLieu")), Tour[].class);
                    if (tours != null && tours.length > 0) {
                        danhSachTour.clear();
                        tenTourSpinner.clear();
                        int idxChon = 0;
                        for (int i = 0; i < tours.length; i++) {
                            danhSachTour.add(tours[i]);
                            tenTourSpinner.add("#" + tours[i].id + " - " + tours[i].ten);
                            if (tours[i].id == tourId) {
                                idxChon = i;
                                tenTour = tours[i].ten;
                                tvHeaderSuat.setText("Suất: " + tenTour);
                            }
                        }
                        dangKhoiTaoSpinner = true;
                        tourSpinnerAdapter.notifyDataSetChanged();
                        spnChonTourSuat.setSelection(idxChon);
                    }
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                Log.w(TAG, "Khong tai duoc danh sach tour cho spinner", t);
            }
        });
    }

    private void taiDanhSachSuat() {
        progressSuatList.setVisibility(View.VISIBLE);
        layoutErrorSuat.setVisibility(View.GONE);

        ApiClient.get(this).layDanhSachSuatCuaTour(tourId).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressSuatList.setVisibility(View.GONE);

                if (response.isSuccessful() && response.body() != null) {
                    Object dataObj = response.body().get("duLieu");
                    if (dataObj != null) {
                        Gson gson = new Gson();
                        SuatKhoiHanh[] suatArray = gson.fromJson(gson.toJson(dataObj), SuatKhoiHanh[].class);

                        danhSachSuat.clear();
                        if (suatArray != null && suatArray.length > 0) {
                            for (SuatKhoiHanh s : suatArray) {
                                danhSachSuat.add(s);
                            }
                            suatAdapter.notifyDataSetChanged();
                            rvSuatList.setVisibility(View.VISIBLE);
                            layoutErrorSuat.setVisibility(View.GONE);
                            tvSuatCountSub.setText("Tìm thấy " + danhSachSuat.size() + " suất khởi hành");
                            Log.d(TAG, "Tai thanh cong " + danhSachSuat.size() + " suat khoi hanh");
                        } else {
                            rvSuatList.setVisibility(View.GONE);
                            layoutErrorSuat.setVisibility(View.VISIBLE);
                            tvErrorSuatMsg.setText("Chưa có suất khởi hành nào cho tour này");
                            tvSuatCountSub.setText("0 suất khởi hành");
                        }
                        return;
                    }
                }

                rvSuatList.setVisibility(View.GONE);
                layoutErrorSuat.setVisibility(View.VISIBLE);
                if (ApiHelper.xuLyNeuHetPhien(SuatListActivity.this, response)) return;
                tvErrorSuatMsg.setText(ApiHelper.parseLoi(response, "Không tải được danh sách suất"));
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressSuatList.setVisibility(View.GONE);
                rvSuatList.setVisibility(View.GONE);
                layoutErrorSuat.setVisibility(View.VISIBLE);
                tvErrorSuatMsg.setText("Lỗi kết nối máy chủ: " + t.getMessage());
                Log.e(TAG, "Loi tai suat khoi hanh", t);
            }
        });
    }

    @Override
    public void onEditSuat(SuatKhoiHanh suat) {
        Intent intent = new Intent(SuatListActivity.this, SuatFormActivity.class);
        intent.putExtra("EXTRA_TOUR_ID", suat.tourId > 0 ? suat.tourId : tourId);
        intent.putExtra("EXTRA_TOUR_TEN", tenTour);
        intent.putExtra("EXTRA_SUAT", suat);
        startActivity(intent);
    }

    @Override
    public void onChangeStatusSuat(SuatKhoiHanh suat) {
        final String[] maTrangThai = {"MO_BAN", "KHOI_HANH", "HOAN_TAT", "HET_CHO", "DA_HUY"};
        final String[] tenHienThi = {
                "Mở bán (MO_BAN)",
                "Đang khởi hành (KHOI_HANH)",
                "Đã hoàn tất chuyến (HOAN_TAT)",
                "Hết chỗ (HET_CHO)",
                "Đã hủy (DA_HUY)"
        };
        int macDinh = 0;
        for (int i = 0; i < maTrangThai.length; i++) {
            if (maTrangThai[i].equalsIgnoreCase(suat.trangThai)) {
                macDinh = i;
                break;
            }
        }
        final int[] chon = {macDinh};

        new AlertDialog.Builder(this)
                .setTitle("Cập nhật trạng thái suất #" + suat.id)
                .setSingleChoiceItems(tenHienThi, macDinh, (d, which) -> chon[0] = which)
                .setPositiveButton("Lưu Trạng Thái", (d, w) -> capNhatTrangThaiSuat(suat.id, maTrangThai[chon[0]]))
                .setNegativeButton("Hủy", null)
                .show();
    }

    private void capNhatTrangThaiSuat(int suatId, String trangThaiMoi) {
        progressSuatList.setVisibility(View.VISIBLE);
        Map<String, Object> body = new HashMap<>();
        body.put("trang_thai", trangThaiMoi);
        ApiClient.get(this).capNhatSuat(suatId, body).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressSuatList.setVisibility(View.GONE);
                if (response.isSuccessful()) {
                    String thongBao = "Đã chuyển suất #" + suatId + " sang " + trangThaiMoi;
                    if (response.body() != null && response.body().get("thongBao") != null) {
                        thongBao = response.body().get("thongBao").toString();
                    }
                    Snackbar.make(rootSuatList, thongBao, Snackbar.LENGTH_LONG).show();
                    taiDanhSachSuat();
                } else {
                    Toast.makeText(SuatListActivity.this, "Cập nhật thất bại (Mã: " + response.code() + ")", Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressSuatList.setVisibility(View.GONE);
                Toast.makeText(SuatListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }

    @Override
    public void onDeleteSuat(SuatKhoiHanh suat) {
        new AlertDialog.Builder(this)
            .setTitle("Xác nhận hủy / xóa Suất")
            .setMessage("Bạn có chắc chắn muốn hủy hoặc xóa suất ngày " + suat.ngayDi + " lúc " + suat.gioTapTrung + "?\n(Nếu suất đã có đơn đặt chỗ, hệ thống sẽ chuyển sang trạng thái ĐÃ HỦY)")
            .setIcon(android.R.drawable.ic_dialog_alert)
            .setPositiveButton("Xác Nhận", (dialog, which) -> thucHienXoaSuat(suat))
            .setNegativeButton("Quay Lại", null)
            .show();
    }

    private void thucHienXoaSuat(SuatKhoiHanh suat) {
        progressSuatList.setVisibility(View.VISIBLE);

        ApiClient.get(this).xoaSuat(suat.id).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressSuatList.setVisibility(View.GONE);
                if (response.isSuccessful()) {
                    String thongBao = "Đã cập nhật trạng thái suất thành công";
                    if (response.body() != null && response.body().get("thongBao") != null) {
                        thongBao = response.body().get("thongBao").toString();
                    }
                    Snackbar.make(rootSuatList, thongBao, Snackbar.LENGTH_LONG).show();
                    taiDanhSachSuat();
                } else {
                    Toast.makeText(SuatListActivity.this, "Không thể xóa suất. Mã: " + response.code(), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressSuatList.setVisibility(View.GONE);
                Toast.makeText(SuatListActivity.this, "Lỗi kết nối khi xóa: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }
}
