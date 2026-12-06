package com.nhomnoname.ecotouradmin.ui.danhmuc;

import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.models.HuongDanVien;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class HdvListActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";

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

        Log.d(TAG, "Khoi dong HdvListActivity - NhomNoName");

        progressHdvList = findViewById(R.id.progressHdvList);
        layoutErrorHdv = findViewById(R.id.layoutErrorHdv);
        tvErrorHdvMsg = findViewById(R.id.tvErrorHdvMsg);
        tvHdvCountSub = findViewById(R.id.tvHdvCountSub);
        rvHdvList = findViewById(R.id.rvHdvList);
        edtSearchHdv = findViewById(R.id.edtSearchHdv);

        rvHdvList.setLayoutManager(new LinearLayoutManager(this));
        adapter = new HdvAdapter(danhSachHdv);
        rvHdvList.setAdapter(adapter);

        findViewById(R.id.btnBackHdv).setOnClickListener(v -> finish());
        findViewById(R.id.btnRetryHdv).setOnClickListener(v -> taiDanhSachHdv());
        findViewById(R.id.btnRefreshHdv).setOnClickListener(v -> taiDanhSachHdv());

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
                        Log.d(TAG, "Tai thanh cong " + tatCaHdv.size() + " HDV");
                        return;
                    }
                }

                rvHdvList.setVisibility(View.GONE);
                layoutErrorHdv.setVisibility(View.VISIBLE);
                tvErrorHdvMsg.setText("Không tải được dữ liệu HDV (Mã: " + response.code() + ")");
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
                    ? "Chưa có hướng dẫn viên nào trong hệ thống"
                    : "Không tìm thấy hướng dẫn viên phù hợp");
        } else {
            rvHdvList.setVisibility(View.VISIBLE);
            layoutErrorHdv.setVisibility(View.GONE);
        }
    }
}
