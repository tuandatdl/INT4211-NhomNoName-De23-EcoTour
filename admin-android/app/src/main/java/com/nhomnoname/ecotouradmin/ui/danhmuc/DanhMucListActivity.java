package com.nhomnoname.ecotouradmin.ui.danhmuc;

import android.graphics.Color;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.android.material.chip.ChipGroup;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.snackbar.Snackbar;
import com.google.android.material.textfield.TextInputEditText;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.DichVuKem;
import com.nhomnoname.ecotouradmin.models.DiemDen;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class DanhMucListActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";

    private View rootDmList;
    private ProgressBar progressDmList;
    private LinearLayout layoutErrorDm;
    private TextView tvErrorDmMsg, tvDmCountSub;
    private RecyclerView rvDmList;
    private EditText edtSearchDm;
    private ChipGroup chipGroupDmType;

    private boolean cheDoDiemDen = true;
    private final List<DiemDen> tatCaDiemDen = new ArrayList<>();
    private final List<DichVuKem> tatCaDichVu = new ArrayList<>();
    private final List<DiemDen> hienThiDiemDen = new ArrayList<>();
    private final List<DichVuKem> hienThiDichVu = new ArrayList<>();
    private DanhMucAdapter adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_danh_muc_list);

        rootDmList = findViewById(R.id.rootDmList);
        progressDmList = findViewById(R.id.progressDmList);
        layoutErrorDm = findViewById(R.id.layoutErrorDm);
        tvErrorDmMsg = findViewById(R.id.tvErrorDmMsg);
        tvDmCountSub = findViewById(R.id.tvDmCountSub);
        rvDmList = findViewById(R.id.rvDmList);
        edtSearchDm = findViewById(R.id.edtSearchDm);
        chipGroupDmType = findViewById(R.id.chipGroupDmType);
        FloatingActionButton fabAddDm = findViewById(R.id.fabAddDm);

        rvDmList.setLayoutManager(new LinearLayoutManager(this));
        adapter = new DanhMucAdapter();
        rvDmList.setAdapter(adapter);

        findViewById(R.id.btnBackDm).setOnClickListener(v -> finish());
        findViewById(R.id.btnRefreshDm).setOnClickListener(v -> taiDuLieuHienTai());
        findViewById(R.id.btnRetryDm).setOnClickListener(v -> taiDuLieuHienTai());

        fabAddDm.setOnClickListener(v -> {
            if (cheDoDiemDen) {
                moDialogDiemDen(null);
            } else {
                moDialogDichVu(null);
            }
        });

        edtSearchDm.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) {}
            @Override public void onTextChanged(CharSequence s, int start, int before, int count) { apDungBoLoc(); }
            @Override public void afterTextChanged(Editable s) {}
        });

        chipGroupDmType.setOnCheckedStateChangeListener((group, checkedIds) -> {
            if (checkedIds.isEmpty()) return;
            cheDoDiemDen = checkedIds.get(0) == R.id.chipDmDiemDen;
            taiDuLieuHienTai();
        });

        taiDuLieuHienTai();
    }

    private void taiDuLieuHienTai() {
        progressDmList.setVisibility(View.VISIBLE);
        layoutErrorDm.setVisibility(View.GONE);

        Callback<Map<String, Object>> cb = new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                progressDmList.setVisibility(View.GONE);
                if (res.isSuccessful() && res.body() != null && res.body().get("duLieu") != null) {
                    Gson gson = new Gson();
                    String json = gson.toJson(res.body().get("duLieu"));
                    if (cheDoDiemDen) {
                        DiemDen[] arr = gson.fromJson(json, DiemDen[].class);
                        tatCaDiemDen.clear();
                        if (arr != null) for (DiemDen d : arr) tatCaDiemDen.add(d);
                    } else {
                        DichVuKem[] arr = gson.fromJson(json, DichVuKem[].class);
                        tatCaDichVu.clear();
                        if (arr != null) for (DichVuKem dv : arr) tatCaDichVu.add(dv);
                    }
                    apDungBoLoc();
                    return;
                }
                rvDmList.setVisibility(View.GONE);
                layoutErrorDm.setVisibility(View.VISIBLE);
                if (ApiHelper.xuLyNeuHetPhien(DanhMucListActivity.this, res)) return;
                tvErrorDmMsg.setText(ApiHelper.parseLoi(res, "Không tải được dữ liệu danh mục"));
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressDmList.setVisibility(View.GONE);
                rvDmList.setVisibility(View.GONE);
                layoutErrorDm.setVisibility(View.VISIBLE);
                tvErrorDmMsg.setText("Lỗi mạng: " + t.getMessage());
            }
        };

        if (cheDoDiemDen) {
            ApiClient.get(this).layDanhSachDiemDen().enqueue(cb);
        } else {
            ApiClient.get(this).layDanhSachDichVuKem().enqueue(cb);
        }
    }

    private void apDungBoLoc() {
        String q = edtSearchDm.getText() != null
                ? edtSearchDm.getText().toString().trim().toLowerCase(Locale.ROOT)
                : "";

        if (cheDoDiemDen) {
            hienThiDiemDen.clear();
            for (DiemDen d : tatCaDiemDen) {
                boolean khop = q.isEmpty()
                        || (d.ten != null && d.ten.toLowerCase(Locale.ROOT).contains(q))
                        || (d.khuVuc != null && d.khuVuc.toLowerCase(Locale.ROOT).contains(q))
                        || (d.moTa != null && d.moTa.toLowerCase(Locale.ROOT).contains(q));
                if (khop) hienThiDiemDen.add(d);
            }
            tvDmCountSub.setText("Điểm đến: " + hienThiDiemDen.size() + " / " + tatCaDiemDen.size());
        } else {
            hienThiDichVu.clear();
            for (DichVuKem dv : tatCaDichVu) {
                boolean khop = q.isEmpty()
                        || (dv.ten != null && dv.ten.toLowerCase(Locale.ROOT).contains(q))
                        || (dv.donVi != null && dv.donVi.toLowerCase(Locale.ROOT).contains(q));
                if (khop) hienThiDichVu.add(dv);
            }
            tvDmCountSub.setText("Dịch vụ kèm: " + hienThiDichVu.size() + " / " + tatCaDichVu.size());
        }

        adapter.notifyDataSetChanged();
        boolean rong = cheDoDiemDen ? hienThiDiemDen.isEmpty() : hienThiDichVu.isEmpty();
        if (rong) {
            rvDmList.setVisibility(View.GONE);
            layoutErrorDm.setVisibility(View.VISIBLE);
            tvErrorDmMsg.setText("Không có mục nào khớp. Nhấn + để thêm mới.");
        } else {
            rvDmList.setVisibility(View.VISIBLE);
            layoutErrorDm.setVisibility(View.GONE);
        }
    }

    private void moDialogDiemDen(DiemDen sua) {
        View v = LayoutInflater.from(this).inflate(R.layout.dialog_diem_den_form, null);
        TextInputEditText edtTen = v.findViewById(R.id.edtDdTen);
        Spinner spnKhuVuc = v.findViewById(R.id.spnDdKhuVuc);
        TextInputEditText edtMoTa = v.findViewById(R.id.edtDdMoTa);
        TextInputEditText edtViDo = v.findViewById(R.id.edtDdViDo);
        TextInputEditText edtKinhDo = v.findViewById(R.id.edtDdKinhDo);
        TextInputEditText edtAnhUrl = v.findViewById(R.id.edtDdAnhUrl);

        String[] khuVucs = {"Cần Giờ", "Vũng Tàu", "Liên tuyến"};
        spnKhuVuc.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, khuVucs));

        if (sua != null) {
            edtTen.setText(sua.ten);
            for (int i = 0; i < khuVucs.length; i++) {
                if (khuVucs[i].equalsIgnoreCase(sua.khuVuc)) spnKhuVuc.setSelection(i);
            }
            edtMoTa.setText(sua.moTa != null ? sua.moTa : "");
            if (sua.viDo != null) edtViDo.setText(String.valueOf(sua.viDo));
            if (sua.kinhDo != null) edtKinhDo.setText(String.valueOf(sua.kinhDo));
            edtAnhUrl.setText(sua.anhUrl != null ? sua.anhUrl : "");
        }

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle(sua == null ? "Thêm Điểm Đến Sinh Thái" : "Sửa Điểm Đến #" + sua.id)
                .setView(v)
                .setPositiveButton("Lưu", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(btn -> {
            String ten = edtTen.getText() != null ? edtTen.getText().toString().trim() : "";
            if (ten.isEmpty()) {
                edtTen.setError("Vui lòng nhập tên điểm đến");
                edtTen.requestFocus();
                return;
            }
            Map<String, Object> body = new HashMap<>();
            body.put("ten", ten);
            body.put("khu_vuc", khuVucs[spnKhuVuc.getSelectedItemPosition()]);
            String moTa = edtMoTa.getText() != null ? edtMoTa.getText().toString().trim() : "";
            String viDoStr = edtViDo.getText() != null ? edtViDo.getText().toString().trim() : "";
            String kinhDoStr = edtKinhDo.getText() != null ? edtKinhDo.getText().toString().trim() : "";
            String anhUrl = edtAnhUrl.getText() != null ? edtAnhUrl.getText().toString().trim() : "";

            body.put("mo_ta", moTa.isEmpty() ? null : moTa);
            if (!viDoStr.isEmpty()) {
                try {
                    double viDo = Double.parseDouble(viDoStr);
                    if (viDo < -90 || viDo > 90) throw new NumberFormatException();
                    body.put("vi_do", viDo);
                } catch (NumberFormatException e) {
                    edtViDo.setError("Vĩ độ phải là số từ -90 đến 90");
                    edtViDo.requestFocus();
                    return;
                }
            }
            if (!kinhDoStr.isEmpty()) {
                try {
                    double kinhDo = Double.parseDouble(kinhDoStr);
                    if (kinhDo < -180 || kinhDo > 180) throw new NumberFormatException();
                    body.put("kinh_do", kinhDo);
                } catch (NumberFormatException e) {
                    edtKinhDo.setError("Kinh độ phải là số từ -180 đến 180");
                    edtKinhDo.requestFocus();
                    return;
                }
            }
            body.put("anh_url", anhUrl.isEmpty() ? null : anhUrl);

            dialog.dismiss();
            goiApiLuu(sua == null ? ApiClient.get(this).themDiemDen(body) : ApiClient.get(this).capNhatDiemDen(sua.id, body));
        }));
        dialog.show();
    }

    private void moDialogDichVu(DichVuKem sua) {
        View v = LayoutInflater.from(this).inflate(R.layout.dialog_dich_vu_form, null);
        TextInputEditText edtTen = v.findViewById(R.id.edtDvTen);
        TextInputEditText edtGia = v.findViewById(R.id.edtDvGia);
        TextInputEditText edtDonVi = v.findViewById(R.id.edtDvDonVi);

        if (sua != null) {
            edtTen.setText(sua.ten);
            edtGia.setText(String.valueOf(Math.round(sua.gia)));
            edtDonVi.setText(sua.donVi != null ? sua.donVi : "người");
        }

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle(sua == null ? "Thêm Dịch Vụ Kèm Theo" : "Sửa Dịch Vụ #" + sua.id)
                .setView(v)
                .setPositiveButton("Lưu", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(btn -> {
            String ten = edtTen.getText() != null ? edtTen.getText().toString().trim() : "";
            String giaStr = edtGia.getText() != null ? edtGia.getText().toString().trim() : "";
            String donVi = edtDonVi.getText() != null ? edtDonVi.getText().toString().trim() : "người";
            if (ten.isEmpty()) {
                edtTen.setError("Vui lòng nhập tên dịch vụ");
                edtTen.requestFocus();
                return;
            }
            double gia;
            try {
                gia = Double.parseDouble(giaStr);
                if (gia < 0) throw new NumberFormatException();
            } catch (NumberFormatException e) {
                edtGia.setError("Giá dịch vụ không hợp lệ");
                edtGia.requestFocus();
                return;
            }

            Map<String, Object> body = new HashMap<>();
            body.put("ten", ten);
            body.put("gia", gia);
            body.put("don_vi", donVi.isEmpty() ? "người" : donVi);

            dialog.dismiss();
            goiApiLuu(sua == null ? ApiClient.get(this).themDichVuKem(body) : ApiClient.get(this).capNhatDichVuKem(sua.id, body));
        }));
        dialog.show();
    }

    private void goiApiLuu(Call<Map<String, Object>> call) {
        progressDmList.setVisibility(View.VISIBLE);
        call.enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> c, Response<Map<String, Object>> res) {
                progressDmList.setVisibility(View.GONE);
                if (res.isSuccessful()) {
                    String msg = res.body() != null && res.body().get("thongBao") != null
                            ? res.body().get("thongBao").toString()
                            : "Thao tác thành công";
                    Snackbar.make(rootDmList, msg, Snackbar.LENGTH_SHORT).show();
                    taiDuLieuHienTai();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(DanhMucListActivity.this, res)) return;
                    Toast.makeText(DanhMucListActivity.this, ApiHelper.parseLoi(res, "Lưu thất bại"), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> c, Throwable t) {
                progressDmList.setVisibility(View.GONE);
                Toast.makeText(DanhMucListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }

    private void xacNhanXoa(int id, String ten) {
        new AlertDialog.Builder(this)
                .setTitle("Xác nhận xóa")
                .setMessage("Bạn có chắc muốn xóa \"" + ten + "\"?")
                .setPositiveButton("Xóa", (d, w) -> goiApiLuu(
                        cheDoDiemDen
                                ? ApiClient.get(this).xoaDiemDen(id)
                                : ApiClient.get(this).xoaDichVuKem(id)
                ))
                .setNegativeButton("Hủy", null)
                .show();
    }

    private class DanhMucAdapter extends RecyclerView.Adapter<DanhMucAdapter.DmViewHolder> {
        private final DecimalFormat fmt = new DecimalFormat("#,###");

        @NonNull
        @Override
        public DmViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
            View v = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_danh_muc, parent, false);
            return new DmViewHolder(v);
        }

        @Override
        public void onBindViewHolder(@NonNull DmViewHolder h, int position) {
            if (cheDoDiemDen) {
                DiemDen d = hienThiDiemDen.get(position);
                h.tvDmBadge.setText(d.khuVuc != null ? d.khuVuc : "Điểm đến");
                h.tvDmBadge.setTextColor(Color.parseColor("#15803D"));
                h.tvDmBadge.setBackgroundColor(Color.parseColor("#DCFCE7"));
                h.tvDmId.setText("#" + d.id);
                h.tvDmTitle.setText(d.ten);
                h.tvDmSub.setText(d.moTa != null && !d.moTa.isEmpty() ? d.moTa : "Điểm tham quan du lịch sinh thái");
                h.btnEditDm.setOnClickListener(v -> moDialogDiemDen(d));
                h.btnDeleteDm.setOnClickListener(v -> xacNhanXoa(d.id, d.ten));
            } else {
                DichVuKem dv = hienThiDichVu.get(position);
                h.tvDmBadge.setText("DỊCH VỤ");
                h.tvDmBadge.setTextColor(Color.parseColor("#0369A1"));
                h.tvDmBadge.setBackgroundColor(Color.parseColor("#E0F2FE"));
                h.tvDmId.setText("#" + dv.id);
                h.tvDmTitle.setText(dv.ten);
                h.tvDmSub.setText("Đơn giá: " + fmt.format(Math.round(dv.gia)) + " đ / " + (dv.donVi != null ? dv.donVi : "người"));
                h.btnEditDm.setOnClickListener(v -> moDialogDichVu(dv));
                h.btnDeleteDm.setOnClickListener(v -> xacNhanXoa(dv.id, dv.ten));
            }
        }

        @Override
        public int getItemCount() {
            return cheDoDiemDen ? hienThiDiemDen.size() : hienThiDichVu.size();
        }

        class DmViewHolder extends RecyclerView.ViewHolder {
            TextView tvDmBadge, tvDmId, tvDmTitle, tvDmSub;
            Button btnEditDm, btnDeleteDm;

            DmViewHolder(@NonNull View itemView) {
                super(itemView);
                tvDmBadge = itemView.findViewById(R.id.tvDmBadge);
                tvDmId = itemView.findViewById(R.id.tvDmId);
                tvDmTitle = itemView.findViewById(R.id.tvDmTitle);
                tvDmSub = itemView.findViewById(R.id.tvDmSub);
                btnEditDm = itemView.findViewById(R.id.btnEditDm);
                btnDeleteDm = itemView.findViewById(R.id.btnDeleteDm);
            }
        }
    }
}
