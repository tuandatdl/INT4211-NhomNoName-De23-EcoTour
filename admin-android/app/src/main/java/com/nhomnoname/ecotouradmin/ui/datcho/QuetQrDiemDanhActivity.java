package com.nhomnoname.ecotouradmin.ui.datcho;

import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;
import androidx.activity.result.ActivityResultLauncher;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import com.journeyapps.barcodescanner.ScanContract;
import com.journeyapps.barcodescanner.ScanOptions;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import java.util.HashMap;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class QuetQrDiemDanhActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";
    private EditText edtMaVeThuCong;
    private ProgressBar progressQuetQr;
    private TextView tvKetQuaDiemDanh;
    private Button btnMoCamera;
    private Button btnXacNhan;
    private boolean dangGui = false;

    private final ActivityResultLauncher<ScanOptions> barcodeLauncher = registerForActivityResult(
            new ScanContract(),
            result -> {
                if (result.getContents() != null) {
                    String maQr = result.getContents().trim();
                    edtMaVeThuCong.setText(maQr);
                    goiApiDiemDanh(maQr);
                }
            }
    );

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_quet_qr);

        edtMaVeThuCong = findViewById(R.id.edtMaVeThuCong);
        progressQuetQr = findViewById(R.id.progressQuetQr);
        tvKetQuaDiemDanh = findViewById(R.id.tvKetQuaDiemDanh);
        btnMoCamera = findViewById(R.id.btnMoCameraQuetQr);
        btnXacNhan = findViewById(R.id.btnXacNhanDiemDanh);
        findViewById(R.id.btnBackQr).setOnClickListener(v -> finish());

        // Yeu cau C.1.9: Khong mat du lieu khi xoay man hinh
        if (savedInstanceState != null) {
            edtMaVeThuCong.setText(savedInstanceState.getString("ma_ve_nhap_do", ""));
            tvKetQuaDiemDanh.setText(savedInstanceState.getString("ket_qua_cu", ""));
        }

        btnMoCamera.setOnClickListener(v -> {
            ScanOptions options = new ScanOptions();
            options.setPrompt("Đưa mã QR vé điện tử EcoTour vào khung hình");
            options.setBeepEnabled(true);
            options.setOrientationLocked(false);
            barcodeLauncher.launch(options);
        });

        btnXacNhan.setOnClickListener(v -> {
            String maVe = edtMaVeThuCong.getText().toString().trim();
            if (maVe.isEmpty()) {
                edtMaVeThuCong.setError("Vui lòng quét hoặc nhập mã vé QR");
                return;
            }
            goiApiDiemDanh(maVe);
        });
    }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        outState.putString("ma_ve_nhap_do", edtMaVeThuCong.getText().toString());
        outState.putString("ket_qua_cu", tvKetQuaDiemDanh.getText().toString());
    }

    private void setDangGui(boolean loading) {
        dangGui = loading;
        progressQuetQr.setVisibility(loading ? View.VISIBLE : View.GONE);
        if (btnXacNhan != null) btnXacNhan.setEnabled(!loading);
        if (btnMoCamera != null) btnMoCamera.setEnabled(!loading);
    }

    private void goiApiDiemDanh(String maVe) {
        if (dangGui) return;
        setDangGui(true);
        Map<String, Object> body = new HashMap<>();
        body.put("maVe", maVe);

        ApiClient.get(this).diemDanhTour(body).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                setDangGui(false);
                if (res.isSuccessful() && res.body() != null) {
                    Map<String, Object> data = res.body();
                    String thongBao = data.get("thongBao") != null ? String.valueOf(data.get("thongBao")) : "Điểm danh thành công!";
                    StringBuilder sb = new StringBuilder("ĐIỂM DANH THÀNH CÔNG!\n");
                    sb.append("• Mã vé: ").append(maVe).append("\n");
                    sb.append("• Kết quả: ").append(thongBao);
                    if (data.get("donDat") instanceof Map) {
                        Map<String, Object> donDat = (Map<String, Object>) data.get("donDat");
                        if (donDat.get("ten_tour") != null) {
                            sb.append("\n• Tour: ").append(donDat.get("ten_tour"));
                        }
                        if (donDat.get("ho_ten_khach") != null) {
                            sb.append("\n• Trưởng đoàn: ").append(donDat.get("ho_ten_khach"));
                        }
                    }
                    tvKetQuaDiemDanh.setText(sb.toString());
                    Log.i(TAG, "Diem danh QR thanh cong cho ma ve: " + maVe);
                    Toast.makeText(QuetQrDiemDanhActivity.this, "Điểm danh đoàn khách thành công!", Toast.LENGTH_SHORT).show();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(QuetQrDiemDanhActivity.this, res)) return;
                    String loiChiTiet = ApiHelper.parseLoi(res, "Vé không hợp lệ, đã bị hủy hoặc không thể điểm danh");
                    tvKetQuaDiemDanh.setText("KHÔNG THỂ ĐIỂM DANH:\n• " + loiChiTiet);
                    Toast.makeText(QuetQrDiemDanhActivity.this, loiChiTiet, Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                setDangGui(false);
                Log.e(TAG, "Loi mang khi quet QR diem danh", t);
                Toast.makeText(QuetQrDiemDanhActivity.this, "Lỗi kết nối máy chủ khi điểm danh", Toast.LENGTH_SHORT).show();
            }
        });
    }
}
