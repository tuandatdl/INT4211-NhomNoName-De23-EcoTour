package com.nhomnoname.ecotouradmin.ui.khuyenmai;

import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.android.material.chip.ChipGroup;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.snackbar.Snackbar;
import com.google.android.material.textfield.TextInputEditText;
import com.google.android.material.textfield.TextInputLayout;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.KhuyenMai;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class KhuyenMaiListActivity extends AppCompatActivity implements KhuyenMaiAdapter.OnKhuyenMaiActionListener {
    public static final String TAG = "NhomNoName_Log";

    private View rootKmList;
    private ProgressBar progressKmList;
    private LinearLayout layoutErrorKm;
    private TextView tvErrorKmMsg, tvKmCountSub;
    private RecyclerView rvKmList;
    private EditText edtSearchKm;
    private ChipGroup chipGroupKmFilter;

    private final List<KhuyenMai> tatCaKm = new ArrayList<>();
    private final List<KhuyenMai> danhSachHienThi = new ArrayList<>();
    private KhuyenMaiAdapter adapter;
    private String boLocTrangThai = "TAT_CA";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_khuyen_mai_list);

        rootKmList = findViewById(R.id.rootKmList);
        progressKmList = findViewById(R.id.progressKmList);
        layoutErrorKm = findViewById(R.id.layoutErrorKm);
        tvErrorKmMsg = findViewById(R.id.tvErrorKmMsg);
        tvKmCountSub = findViewById(R.id.tvKmCountSub);
        rvKmList = findViewById(R.id.rvKmList);
        edtSearchKm = findViewById(R.id.edtSearchKm);
        chipGroupKmFilter = findViewById(R.id.chipGroupKmFilter);
        FloatingActionButton fabAddKm = findViewById(R.id.fabAddKm);

        rvKmList.setLayoutManager(new LinearLayoutManager(this));
        adapter = new KhuyenMaiAdapter(danhSachHienThi, this);
        rvKmList.setAdapter(adapter);

        findViewById(R.id.btnBackKm).setOnClickListener(v -> finish());
        findViewById(R.id.btnRefreshKm).setOnClickListener(v -> taiDanhSachKm());
        findViewById(R.id.btnRetryKm).setOnClickListener(v -> taiDanhSachKm());

        fabAddKm.setOnClickListener(v -> moDialogKhuyenMai(null));

        edtSearchKm.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {}

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                apDungBoLoc();
            }

            @Override
            public void afterTextChanged(Editable s) {}
        });

        chipGroupKmFilter.setOnCheckedStateChangeListener((group, checkedIds) -> {
            if (checkedIds.isEmpty()) return;
            int id = checkedIds.get(0);
            if (id == R.id.chipKmActive) {
                boLocTrangThai = "HOAT_DONG";
            } else if (id == R.id.chipKmPaused) {
                boLocTrangThai = "TAM_DUNG";
            } else {
                boLocTrangThai = "TAT_CA";
            }
            apDungBoLoc();
        });

        taiDanhSachKm();
    }

    private void taiDanhSachKm() {
        progressKmList.setVisibility(View.VISIBLE);
        layoutErrorKm.setVisibility(View.GONE);

        ApiClient.get(this).layDanhSachKhuyenMaiQuanLy(null, null).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressKmList.setVisibility(View.GONE);
                if (response.isSuccessful() && response.body() != null && response.body().get("duLieu") != null) {
                    Gson gson = new Gson();
                    KhuyenMai[] arr = gson.fromJson(gson.toJson(response.body().get("duLieu")), KhuyenMai[].class);
                    tatCaKm.clear();
                    if (arr != null) {
                        for (KhuyenMai km : arr) tatCaKm.add(km);
                    }
                    apDungBoLoc();
                    return;
                }
                rvKmList.setVisibility(View.GONE);
                layoutErrorKm.setVisibility(View.VISIBLE);
                if (ApiHelper.xuLyNeuHetPhien(KhuyenMaiListActivity.this, response)) return;
                tvErrorKmMsg.setText(ApiHelper.parseLoi(response, "Không tải được khuyến mãi"));
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressKmList.setVisibility(View.GONE);
                rvKmList.setVisibility(View.GONE);
                layoutErrorKm.setVisibility(View.VISIBLE);
                tvErrorKmMsg.setText("Lỗi kết nối máy chủ: " + t.getMessage());
                Log.e(TAG, "Loi tai danh sach khuyen mai", t);
            }
        });
    }

    private void apDungBoLoc() {
        String q = edtSearchKm.getText() != null
                ? edtSearchKm.getText().toString().trim().toLowerCase(Locale.ROOT)
                : "";

        danhSachHienThi.clear();
        for (KhuyenMai km : tatCaKm) {
            boolean khopTt = "TAT_CA".equals(boLocTrangThai)
                    || boLocTrangThai.equalsIgnoreCase(km.trangThai);
            boolean khopTuKhoa = q.isEmpty()
                    || (km.ma != null && km.ma.toLowerCase(Locale.ROOT).contains(q))
                    || (km.tieuDe != null && km.tieuDe.toLowerCase(Locale.ROOT).contains(q))
                    || (km.moTa != null && km.moTa.toLowerCase(Locale.ROOT).contains(q));
            if (khopTt && khopTuKhoa) {
                danhSachHienThi.add(km);
            }
        }
        adapter.notifyDataSetChanged();
        tvKmCountSub.setText("Hiển thị " + danhSachHienThi.size() + " / " + tatCaKm.size() + " mã ưu đãi");

        if (danhSachHienThi.isEmpty()) {
            rvKmList.setVisibility(View.GONE);
            layoutErrorKm.setVisibility(View.VISIBLE);
            tvErrorKmMsg.setText(tatCaKm.isEmpty()
                    ? "Chưa có mã khuyến mãi nào. Nhấn + để tạo mới."
                    : "Không có mã nào khớp bộ lọc hiện tại.");
        } else {
            rvKmList.setVisibility(View.VISIBLE);
            layoutErrorKm.setVisibility(View.GONE);
        }
    }

    private void moDialogKhuyenMai(KhuyenMai suaKm) {
        View v = LayoutInflater.from(this).inflate(R.layout.dialog_khuyen_mai_form, null);
        TextView tvLockedHint = v.findViewById(R.id.tvKmLockedHint);
        TextInputEditText edtMa = v.findViewById(R.id.edtKmMa);
        TextInputEditText edtTieuDe = v.findViewById(R.id.edtKmTieuDe);
        TextInputEditText edtMoTa = v.findViewById(R.id.edtKmMoTa);
        Spinner spnLoaiGiam = v.findViewById(R.id.spnKmLoaiGiam);
        TextInputEditText edtGiaTri = v.findViewById(R.id.edtKmGiaTri);
        TextInputLayout tilGiamToiDa = v.findViewById(R.id.tilKmGiamToiDa);
        TextInputEditText edtGiamToiDa = v.findViewById(R.id.edtKmGiamToiDa);
        TextInputEditText edtDonToiThieu = v.findViewById(R.id.edtKmDonToiThieu);
        TextInputEditText edtKhachToiThieu = v.findViewById(R.id.edtKmKhachToiThieu);
        TextInputEditText edtGioiHanLuot = v.findViewById(R.id.edtKmGioiHanLuot);
        Spinner spnTrangThai = v.findViewById(R.id.spnKmTrangThai);

        String[] loaiLabels = {"Giảm tiền cố định (đ)", "Giảm theo phần trăm (%)"};
        spnLoaiGiam.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, loaiLabels));

        String[] ttLabels = {"Hoạt động (HOAT_DONG)", "Tạm dừng (TAM_DUNG)"};
        spnTrangThai.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, ttLabels));

        spnLoaiGiam.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int pos, long id) {
                tilGiamToiDa.setVisibility(pos == 1 ? View.VISIBLE : View.GONE);
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) {}
        });

        final boolean khoaGia = suaKm != null && suaKm.daSuDung > 0;
        if (suaKm != null) {
            edtMa.setText(suaKm.ma);
            edtTieuDe.setText(suaKm.tieuDe);
            edtMoTa.setText(suaKm.moTa != null ? suaKm.moTa : "");
            boolean laPhanTram = "PHAN_TRAM".equalsIgnoreCase(suaKm.loaiGiam);
            spnLoaiGiam.setSelection(laPhanTram ? 1 : 0);
            tilGiamToiDa.setVisibility(laPhanTram ? View.VISIBLE : View.GONE);
            edtGiaTri.setText(String.valueOf(Math.round(suaKm.giaTri)));
            if (suaKm.giamToiDa != null && suaKm.giamToiDa > 0) {
                edtGiamToiDa.setText(String.valueOf(Math.round(suaKm.giamToiDa)));
            }
            edtDonToiThieu.setText(String.valueOf(Math.round(suaKm.donToiThieu)));
            edtKhachToiThieu.setText(String.valueOf(Math.max(1, suaKm.soKhachToiThieu)));
            if (suaKm.gioiHanLuot != null && suaKm.gioiHanLuot > 0) {
                edtGioiHanLuot.setText(String.valueOf(suaKm.gioiHanLuot));
            }
            spnTrangThai.setSelection("TAM_DUNG".equalsIgnoreCase(suaKm.trangThai) ? 1 : 0);

            if (khoaGia) {
                tvLockedHint.setVisibility(View.VISIBLE);
                tvLockedHint.setText("Voucher đã có " + suaKm.daSuDung
                        + " lượt dùng: khóa sửa mã, hình thức và mức giảm giá. Bạn chỉ có thể sửa tiêu đề, mô tả, trạng thái hoặc tăng giới hạn lượt.");
                edtMa.setEnabled(false);
                spnLoaiGiam.setEnabled(false);
                edtGiaTri.setEnabled(false);
                edtGiamToiDa.setEnabled(false);
                edtDonToiThieu.setEnabled(false);
                edtKhachToiThieu.setEnabled(false);
                spnLoaiGiam.setAlpha(0.6f);
            }
        } else {
            spnLoaiGiam.setSelection(0);
            tilGiamToiDa.setVisibility(View.GONE);
            edtDonToiThieu.setText("0");
            edtKhachToiThieu.setText("1");
            spnTrangThai.setSelection(0);
        }

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle(suaKm == null ? "Thêm Mã Khuyến Mãi" : "Sửa Mã " + suaKm.ma)
                .setView(v)
                .setPositiveButton("Lưu Mã", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(btn -> {
            String ma = edtMa.getText() != null ? edtMa.getText().toString().trim().toUpperCase(Locale.ROOT) : "";
            String tieuDe = edtTieuDe.getText() != null ? edtTieuDe.getText().toString().trim() : "";
            String moTa = edtMoTa.getText() != null ? edtMoTa.getText().toString().trim() : "";
            String giaTriStr = edtGiaTri.getText() != null ? edtGiaTri.getText().toString().trim() : "";
            String giamMaxStr = edtGiamToiDa.getText() != null ? edtGiamToiDa.getText().toString().trim() : "";
            String donMinStr = edtDonToiThieu.getText() != null ? edtDonToiThieu.getText().toString().trim() : "0";
            String khachMinStr = edtKhachToiThieu.getText() != null ? edtKhachToiThieu.getText().toString().trim() : "1";
            String gioiHanStr = edtGioiHanLuot.getText() != null ? edtGioiHanLuot.getText().toString().trim() : "";

            if (ma.length() < 3) {
                edtMa.setError("Mã phải từ 3 ký tự trở lên");
                edtMa.requestFocus();
                return;
            }
            if (tieuDe.isEmpty()) {
                edtTieuDe.setError("Vui lòng nhập tiêu đề");
                edtTieuDe.requestFocus();
                return;
            }
            double giaTri;
            try {
                giaTri = Double.parseDouble(giaTriStr);
            } catch (NumberFormatException e) {
                edtGiaTri.setError("Giá trị giảm không hợp lệ");
                edtGiaTri.requestFocus();
                return;
            }
            boolean laPhanTram = spnLoaiGiam.getSelectedItemPosition() == 1;
            if (giaTri <= 0 || (laPhanTram && giaTri > 100)) {
                edtGiaTri.setError(laPhanTram ? "Phần trăm từ 1 đến 100" : "Số tiền giảm phải > 0");
                edtGiaTri.requestFocus();
                return;
            }

            Double giamToiDaVal = null;
            if (laPhanTram && !giamMaxStr.isEmpty()) {
                try {
                    giamToiDaVal = Double.parseDouble(giamMaxStr);
                    if (giamToiDaVal <= 0) throw new NumberFormatException();
                } catch (NumberFormatException e) {
                    edtGiamToiDa.setError("Mức giảm tối đa phải là số > 0");
                    edtGiamToiDa.requestFocus();
                    return;
                }
            }
            double donToiThieuVal = 0;
            if (!donMinStr.isEmpty()) {
                try {
                    donToiThieuVal = Double.parseDouble(donMinStr);
                    if (donToiThieuVal < 0) throw new NumberFormatException();
                } catch (NumberFormatException e) {
                    edtDonToiThieu.setError("Đơn tối thiểu không được âm");
                    edtDonToiThieu.requestFocus();
                    return;
                }
            }
            int soKhachMinVal = 1;
            if (!khachMinStr.isEmpty()) {
                try {
                    soKhachMinVal = Integer.parseInt(khachMinStr);
                    if (soKhachMinVal < 1) throw new NumberFormatException();
                } catch (NumberFormatException e) {
                    edtKhachToiThieu.setError("Số khách tối thiểu phải >= 1");
                    edtKhachToiThieu.requestFocus();
                    return;
                }
            }
            Integer gioiHanVal = null;
            if (!gioiHanStr.isEmpty()) {
                try {
                    gioiHanVal = Integer.parseInt(gioiHanStr);
                    if (gioiHanVal < 1) throw new NumberFormatException();
                    if (khoaGia && gioiHanVal < suaKm.daSuDung) {
                        edtGioiHanLuot.setError("Không thể nhỏ hơn số lượt đã dùng (" + suaKm.daSuDung + ")");
                        edtGioiHanLuot.requestFocus();
                        return;
                    }
                } catch (NumberFormatException e) {
                    edtGioiHanLuot.setError("Giới hạn lượt phải >= 1");
                    edtGioiHanLuot.requestFocus();
                    return;
                }
            }

            Map<String, Object> body = new HashMap<>();
            if (khoaGia) {
                body.put("ma", suaKm.ma);
                body.put("loai_giam", suaKm.loaiGiam);
                body.put("gia_tri", suaKm.giaTri);
                body.put("giam_toi_da", suaKm.giamToiDa);
                body.put("don_toi_thieu", suaKm.donToiThieu);
                body.put("so_khach_toi_thieu", Math.max(1, suaKm.soKhachToiThieu));
            } else {
                body.put("ma", ma);
                body.put("loai_giam", laPhanTram ? "PHAN_TRAM" : "CO_DINH");
                body.put("gia_tri", giaTri);
                body.put("giam_toi_da", giamToiDaVal);
                body.put("don_toi_thieu", donToiThieuVal);
                body.put("so_khach_toi_thieu", soKhachMinVal);
            }
            body.put("tieu_de", tieuDe);
            body.put("mo_ta", moTa.isEmpty() ? null : moTa);
            body.put("gioi_han_luot", gioiHanVal);
            body.put("trang_thai", spnTrangThai.getSelectedItemPosition() == 1 ? "TAM_DUNG" : "HOAT_DONG");

            dialog.dismiss();
            luuKhuyenMai(suaKm, body);
        }));

        dialog.show();
    }

    private void luuKhuyenMai(KhuyenMai suaKm, Map<String, Object> body) {
        progressKmList.setVisibility(View.VISIBLE);
        Callback<Map<String, Object>> cb = new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                progressKmList.setVisibility(View.GONE);
                if (res.isSuccessful()) {
                    String msg = res.body() != null && res.body().get("thongBao") != null
                            ? res.body().get("thongBao").toString()
                            : "Đã lưu mã khuyến mãi";
                    Snackbar.make(rootKmList, msg, Snackbar.LENGTH_SHORT).show();
                    taiDanhSachKm();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(KhuyenMaiListActivity.this, res)) return;
                    Toast.makeText(KhuyenMaiListActivity.this, ApiHelper.parseLoi(res, "Lưu khuyến mãi thất bại"), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressKmList.setVisibility(View.GONE);
                Toast.makeText(KhuyenMaiListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        };

        if (suaKm == null) {
            ApiClient.get(this).themKhuyenMai(body).enqueue(cb);
        } else {
            ApiClient.get(this).capNhatKhuyenMai(suaKm.id, body).enqueue(cb);
        }
    }

    @Override
    public void onToggleTrangThai(KhuyenMai km) {
        String trangThaiMoi = "HOAT_DONG".equalsIgnoreCase(km.trangThai) ? "TAM_DUNG" : "HOAT_DONG";
        Map<String, Object> body = new HashMap<>();
        body.put("ma", km.ma);
        body.put("tieu_de", km.tieuDe);
        body.put("mo_ta", km.moTa);
        body.put("loai_giam", km.loaiGiam);
        body.put("gia_tri", km.giaTri);
        body.put("giam_toi_da", km.giamToiDa);
        body.put("don_toi_thieu", km.donToiThieu);
        body.put("so_khach_toi_thieu", Math.max(1, km.soKhachToiThieu));
        body.put("gioi_han_luot", km.gioiHanLuot);
        body.put("trang_thai", trangThaiMoi);
        luuKhuyenMai(km, body);
    }

    @Override
    public void onEditKm(KhuyenMai km) {
        moDialogKhuyenMai(km);
    }

    @Override
    public void onDeleteKm(KhuyenMai km) {
        new AlertDialog.Builder(this)
                .setTitle("Xóa / Tạm dừng mã " + km.ma)
                .setMessage("Bạn chắc chắn muốn xóa mã \"" + km.ma + "\"?\n(Nếu mã đã có đơn áp dụng, hệ thống sẽ chuyển sang TẠM DỪNG để giữ lịch sử)")
                .setPositiveButton("Xác nhận", (d, w) -> {
                    progressKmList.setVisibility(View.VISIBLE);
                    ApiClient.get(this).xoaKhuyenMai(km.id).enqueue(new Callback<Map<String, Object>>() {
                        @Override
                        public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                            progressKmList.setVisibility(View.GONE);
                            if (res.isSuccessful()) {
                                String msg = res.body() != null && res.body().get("thongBao") != null
                                        ? res.body().get("thongBao").toString()
                                        : "Đã xử lý mã khuyến mãi";
                                Snackbar.make(rootKmList, msg, Snackbar.LENGTH_LONG).show();
                                taiDanhSachKm();
                            } else {
                                if (ApiHelper.xuLyNeuHetPhien(KhuyenMaiListActivity.this, res)) return;
                                Toast.makeText(KhuyenMaiListActivity.this, ApiHelper.parseLoi(res, "Không thể xóa mã"), Toast.LENGTH_LONG).show();
                            }
                        }

                        @Override
                        public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                            progressKmList.setVisibility(View.GONE);
                            Toast.makeText(KhuyenMaiListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
                        }
                    });
                })
                .setNegativeButton("Quay lại", null)
                .show();
    }
}
