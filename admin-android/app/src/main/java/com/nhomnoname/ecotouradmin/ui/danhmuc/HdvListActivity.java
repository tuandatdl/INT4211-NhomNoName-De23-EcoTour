package com.nhomnoname.ecotouradmin.ui.danhmuc;

import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.LayoutInflater;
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
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.snackbar.Snackbar;
import com.google.android.material.textfield.TextInputEditText;
import com.google.android.material.textfield.TextInputLayout;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.HuongDanVien;
import com.nhomnoname.ecotouradmin.utils.ValidateUtil;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class HdvListActivity extends AppCompatActivity implements HdvAdapter.OnHdvActionListener {
    public static final String TAG = "NhomNoName_Log";

    private View rootHdvList;
    private ProgressBar progressHdvList;
    private LinearLayout layoutErrorHdv;
    private TextView tvErrorHdvMsg, tvHdvCountSub;
    private RecyclerView rvHdvList;
    private EditText edtSearchHdv;

    private final List<HuongDanVien> tatCaHdv = new ArrayList<>();
    private final List<HuongDanVien> danhSachHdv = new ArrayList<>();
    private HdvAdapter adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_hdv_list);

        Log.d(TAG, "Khoi dong HdvListActivity");

        rootHdvList = findViewById(R.id.rootHdvList);
        progressHdvList = findViewById(R.id.progressHdvList);
        layoutErrorHdv = findViewById(R.id.layoutErrorHdv);
        tvErrorHdvMsg = findViewById(R.id.tvErrorHdvMsg);
        tvHdvCountSub = findViewById(R.id.tvHdvCountSub);
        rvHdvList = findViewById(R.id.rvHdvList);
        edtSearchHdv = findViewById(R.id.edtSearchHdv);
        FloatingActionButton fabAddHdv = findViewById(R.id.fabAddHdv);

        rvHdvList.setLayoutManager(new LinearLayoutManager(this));
        adapter = new HdvAdapter(danhSachHdv, this);
        rvHdvList.setAdapter(adapter);

        findViewById(R.id.btnBackHdv).setOnClickListener(v -> finish());
        findViewById(R.id.btnRetryHdv).setOnClickListener(v -> taiDanhSachHdv());
        findViewById(R.id.btnRefreshHdv).setOnClickListener(v -> taiDanhSachHdv());
        fabAddHdv.setOnClickListener(v -> moDialogHdv(null));

        edtSearchHdv.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {}

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                locHdv();
            }

            @Override
            public void afterTextChanged(Editable s) {}
        });

        taiDanhSachHdv();
    }

    private void taiDanhSachHdv() {
        progressHdvList.setVisibility(View.VISIBLE);
        layoutErrorHdv.setVisibility(View.GONE);

        ApiClient.get(this).layDanhSachHdv().enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressHdvList.setVisibility(View.GONE);

                if (response.isSuccessful() && response.body() != null) {
                    Object dataObj = response.body().get("duLieu");
                    if (dataObj != null) {
                        Gson gson = new Gson();
                        HuongDanVien[] hdvArray = gson.fromJson(gson.toJson(dataObj), HuongDanVien[].class);

                        tatCaHdv.clear();
                        if (hdvArray != null) {
                            for (HuongDanVien h : hdvArray) {
                                tatCaHdv.add(h);
                            }
                        }
                        locHdv();
                        return;
                    }
                }

                rvHdvList.setVisibility(View.GONE);
                layoutErrorHdv.setVisibility(View.VISIBLE);
                if (ApiHelper.xuLyNeuHetPhien(HdvListActivity.this, response)) return;
                tvErrorHdvMsg.setText(ApiHelper.parseLoi(response, "Không tải được dữ liệu HDV"));
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressHdvList.setVisibility(View.GONE);
                rvHdvList.setVisibility(View.GONE);
                layoutErrorHdv.setVisibility(View.VISIBLE);
                tvErrorHdvMsg.setText("Lỗi kết nối máy chủ: " + t.getMessage());
                Log.e(TAG, "Loi tai danh sach HDV", t);
            }
        });
    }

    private void locHdv() {
        String q = edtSearchHdv.getText() != null
                ? edtSearchHdv.getText().toString().trim().toLowerCase(Locale.ROOT)
                : "";

        danhSachHdv.clear();
        for (HuongDanVien h : tatCaHdv) {
            boolean khop = q.isEmpty()
                    || (h.hoTen != null && h.hoTen.toLowerCase(Locale.ROOT).contains(q))
                    || (h.ngonNgu != null && h.ngonNgu.toLowerCase(Locale.ROOT).contains(q))
                    || (h.sdt != null && h.sdt.toLowerCase(Locale.ROOT).contains(q));
            if (khop) {
                danhSachHdv.add(h);
            }
        }

        adapter.notifyDataSetChanged();
        tvHdvCountSub.setText("Hiển thị " + danhSachHdv.size() + " / " + tatCaHdv.size() + " hướng dẫn viên");

        if (danhSachHdv.isEmpty()) {
            rvHdvList.setVisibility(View.GONE);
            layoutErrorHdv.setVisibility(View.VISIBLE);
            tvErrorHdvMsg.setText(tatCaHdv.isEmpty()
                    ? "Chưa có hướng dẫn viên nào. Nhấn + để thêm mới."
                    : "Không tìm thấy hướng dẫn viên phù hợp");
        } else {
            rvHdvList.setVisibility(View.VISIBLE);
            layoutErrorHdv.setVisibility(View.GONE);
        }
    }

    private void moDialogHdv(HuongDanVien suaHdv) {
        View v = LayoutInflater.from(this).inflate(R.layout.dialog_hdv_form, null);
        TextInputEditText edtHoTen = v.findViewById(R.id.edtHdvHoTen);
        TextInputLayout tilEmail = v.findViewById(R.id.tilHdvEmail);
        TextInputEditText edtEmail = v.findViewById(R.id.edtHdvEmail);
        TextInputLayout tilMatKhau = v.findViewById(R.id.tilHdvMatKhau);
        TextInputEditText edtMatKhau = v.findViewById(R.id.edtHdvMatKhau);
        TextInputEditText edtNgonNgu = v.findViewById(R.id.edtHdvNgonNgu);
        TextInputEditText edtChungChi = v.findViewById(R.id.edtHdvChungChi);
        TextInputEditText edtSdt = v.findViewById(R.id.edtHdvSdt);

        if (suaHdv != null) {
            edtHoTen.setText(suaHdv.hoTen);
            tilEmail.setVisibility(View.GONE);
            tilMatKhau.setVisibility(View.GONE);
            edtNgonNgu.setText(suaHdv.ngonNgu != null ? suaHdv.ngonNgu : "Tiếng Việt");
            edtChungChi.setText(suaHdv.chungChi != null ? suaHdv.chungChi : "");
            edtSdt.setText(suaHdv.sdt != null ? suaHdv.sdt : "");
        }

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle(suaHdv == null ? "Thêm Hướng Dẫn Viên" : "Cập Nhật HDV #" + suaHdv.id)
                .setView(v)
                .setPositiveButton("Lưu Hồ Sơ", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(btn -> {
            String hoTen = edtHoTen.getText() != null ? edtHoTen.getText().toString().trim() : "";
            String email = edtEmail.getText() != null ? edtEmail.getText().toString().trim() : "";
            String matKhau = edtMatKhau.getText() != null ? edtMatKhau.getText().toString().trim() : "";
            String ngonNgu = edtNgonNgu.getText() != null ? edtNgonNgu.getText().toString().trim() : "Tiếng Việt";
            String chungChi = edtChungChi.getText() != null ? edtChungChi.getText().toString().trim() : "";
            String sdt = edtSdt.getText() != null ? edtSdt.getText().toString().trim() : "";

            String sdtClean = sdt.replaceAll("[\\s.-]", "");

            if (hoTen.length() < 2) {
                edtHoTen.setError("Họ tên HDV phải có ít nhất 2 ký tự");
                edtHoTen.requestFocus();
                return;
            }
            if (suaHdv == null && !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
                edtEmail.setError("Vui lòng nhập địa chỉ email hợp lệ");
                edtEmail.requestFocus();
                return;
            }
            if (suaHdv == null && !matKhau.isEmpty()) {
                String loiMatKhau = ValidateUtil.kiemTraMatKhau(matKhau);
                if (loiMatKhau != null) {
                    edtMatKhau.setError("Mật khẩu phải >= 8 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt");
                    edtMatKhau.requestFocus();
                    return;
                }
            }
            if (!sdtClean.isEmpty() && !sdtClean.matches("^(0|\\+84)[0-9]{9}$")) {
                edtSdt.setError("SĐT không hợp lệ (VD: 0901234567 hoặc +84901234567)");
                edtSdt.requestFocus();
                return;
            }

            Map<String, Object> body = new HashMap<>();
            body.put("ho_ten", hoTen);
            body.put("ngon_ngu", ngonNgu.isEmpty() ? "Tiếng Việt" : ngonNgu);
            body.put("chung_chi", chungChi.isEmpty() ? null : chungChi);
            body.put("sdt", sdtClean.isEmpty() ? null : sdtClean);
            if (suaHdv == null) {
                body.put("email", email);
                body.put("mat_khau", matKhau.isEmpty() ? "EcoTour@123" : matKhau);
            }

            dialog.dismiss();
            luuHdv(suaHdv, body);
        }));

        dialog.show();
    }

    private void luuHdv(HuongDanVien suaHdv, Map<String, Object> body) {
        progressHdvList.setVisibility(View.VISIBLE);
        Callback<Map<String, Object>> cb = new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                progressHdvList.setVisibility(View.GONE);
                if (res.isSuccessful()) {
                    String msg = res.body() != null && res.body().get("thongBao") != null
                            ? res.body().get("thongBao").toString()
                            : "Đã lưu hồ sơ HDV";
                    Snackbar.make(rootHdvList, msg, Snackbar.LENGTH_SHORT).show();
                    taiDanhSachHdv();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(HdvListActivity.this, res)) return;
                    Toast.makeText(HdvListActivity.this, ApiHelper.parseLoi(res, "Lưu HDV thất bại"), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressHdvList.setVisibility(View.GONE);
                Toast.makeText(HdvListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        };

        if (suaHdv == null) {
            ApiClient.get(this).themHdv(body).enqueue(cb);
        } else {
            ApiClient.get(this).capNhatHdv(suaHdv.id, body).enqueue(cb);
        }
    }

    @Override
    public void onEditHdv(HuongDanVien hdv) {
        moDialogHdv(hdv);
    }

    @Override
    public void onDeleteHdv(HuongDanVien hdv) {
        new AlertDialog.Builder(this)
                .setTitle("Xóa Hướng Dẫn Viên")
                .setMessage("Xóa hồ sơ \"" + hdv.hoTen + "\"?\n(Không thể xóa nếu HDV đang phụ trách suất đang mở bán)")
                .setPositiveButton("Xóa", (d, w) -> {
                    progressHdvList.setVisibility(View.VISIBLE);
                    ApiClient.get(this).xoaHdv(hdv.id).enqueue(new Callback<Map<String, Object>>() {
                        @Override
                        public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                            progressHdvList.setVisibility(View.GONE);
                            if (res.isSuccessful()) {
                                String msg = res.body() != null && res.body().get("thongBao") != null
                                        ? res.body().get("thongBao").toString()
                                        : "Đã xóa hướng dẫn viên";
                                Snackbar.make(rootHdvList, msg, Snackbar.LENGTH_LONG).show();
                                taiDanhSachHdv();
                            } else {
                                if (ApiHelper.xuLyNeuHetPhien(HdvListActivity.this, res)) return;
                                Toast.makeText(HdvListActivity.this, ApiHelper.parseLoi(res, "Không thể xóa HDV"), Toast.LENGTH_LONG).show();
                            }
                        }

                        @Override
                        public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                            progressHdvList.setVisibility(View.GONE);
                            Toast.makeText(HdvListActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
                        }
                    });
                })
                .setNegativeButton("Hủy", null)
                .show();
    }
}
