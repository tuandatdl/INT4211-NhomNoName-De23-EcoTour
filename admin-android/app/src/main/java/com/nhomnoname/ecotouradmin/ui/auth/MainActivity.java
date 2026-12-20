package com.nhomnoname.ecotouradmin.ui.auth;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import com.google.android.material.textfield.TextInputEditText;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.api.TokenStore;
import com.nhomnoname.ecotouradmin.models.DatChoItem;
import com.nhomnoname.ecotouradmin.ui.baocao.BaoCaoChartActivity;
import com.nhomnoname.ecotouradmin.ui.danhmuc.DanhMucListActivity;
import com.nhomnoname.ecotouradmin.ui.danhmuc.HdvListActivity;
import com.nhomnoname.ecotouradmin.ui.datcho.DatChoListActivity;
import com.nhomnoname.ecotouradmin.ui.datcho.QuetQrDiemDanhActivity;
import com.nhomnoname.ecotouradmin.ui.khuyenmai.KhuyenMaiListActivity;
import com.nhomnoname.ecotouradmin.ui.suat.SuatListActivity;
import com.nhomnoname.ecotouradmin.ui.tour.TourListActivity;
import com.nhomnoname.ecotouradmin.utils.ValidateUtil;
import java.text.DecimalFormat;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class MainActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";

    private TextView tvKpi1Label, tvKpi1Value, tvKpi2Label, tvKpi2Value, tvKpi3Label, tvKpi3Value;
    private String vaiTro;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        vaiTro = TokenStore.layVaiTro(this);
        String hoTen = TokenStore.layHoTen(this);
        if (hoTen == null || hoTen.trim().isEmpty()) {
            hoTen = "QUAN_TRI".equals(vaiTro) ? "Quản trị viên" : "Điều hành viên";
        }

        TextView tvWelcome = findViewById(R.id.tvWelcome);
        TextView tvAvatarInitial = findViewById(R.id.tvAvatarInitial);
        TextView tvRoleBadge = findViewById(R.id.tvRoleBadge);

        tvWelcome.setText(hoTen);
        tvAvatarInitial.setText(layChuCaiDau(hoTen));
        tvRoleBadge.setText("QUAN_TRI".equals(vaiTro) ? "QUẢN TRỊ VIÊN" : "ĐIỀU HÀNH VIÊN");

        tvKpi1Label = findViewById(R.id.tvKpi1Label);
        tvKpi1Value = findViewById(R.id.tvKpi1Value);
        tvKpi2Label = findViewById(R.id.tvKpi2Label);
        tvKpi2Value = findViewById(R.id.tvKpi2Value);
        tvKpi3Label = findViewById(R.id.tvKpi3Label);
        tvKpi3Value = findViewById(R.id.tvKpi3Value);

        View btnQuanLyTour = findViewById(R.id.btnQuanLyTour);
        View btnQuanLySuat = findViewById(R.id.btnQuanLySuat);
        View btnQuanLyHdv = findViewById(R.id.btnQuanLyHdv);
        View btnQuanLyDatCho = findViewById(R.id.btnQuanLyDatCho);
        View btnQuanLyKhuyenMai = findViewById(R.id.btnQuanLyKhuyenMai);
        View btnQuanLyDanhMuc = findViewById(R.id.btnQuanLyDanhMuc);
        View btnQuetQr = findViewById(R.id.btnQuetQr);
        View btnBaoCao = findViewById(R.id.btnBaoCao);
        View cardQuickQr = findViewById(R.id.cardQuickQr);

        btnQuanLyTour.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, TourListActivity.class)));

        btnQuanLySuat.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, SuatListActivity.class)));

        btnQuanLyHdv.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, HdvListActivity.class)));

        btnQuanLyDatCho.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, DatChoListActivity.class)));

        btnQuanLyKhuyenMai.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, KhuyenMaiListActivity.class)));

        btnQuanLyDanhMuc.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, DanhMucListActivity.class)));

        View.OnClickListener moQuetQr = v ->
                startActivity(new Intent(MainActivity.this, QuetQrDiemDanhActivity.class));
        btnQuetQr.setOnClickListener(moQuetQr);
        cardQuickQr.setOnClickListener(moQuetQr);

        btnBaoCao.setOnClickListener(v ->
                startActivity(new Intent(MainActivity.this, BaoCaoChartActivity.class)));

        // Phân quyền hiển thị theo vai trò (QUAN_TRI xem toàn bộ; DIEU_HANH xem Suất, Đặt chỗ & Quét QR)
        boolean laQuanTri = vaiTro == null || vaiTro.isEmpty() || "QUAN_TRI".equals(vaiTro);
        boolean laDieuHanh = "DIEU_HANH".equals(vaiTro);

        btnQuanLyTour.setVisibility(laQuanTri ? View.VISIBLE : View.GONE);
        btnQuanLySuat.setVisibility((laQuanTri || laDieuHanh) ? View.VISIBLE : View.GONE);
        btnQuanLyHdv.setVisibility(laQuanTri ? View.VISIBLE : View.GONE);
        btnQuanLyKhuyenMai.setVisibility((laQuanTri || laDieuHanh) ? View.VISIBLE : View.GONE);
        btnQuanLyDanhMuc.setVisibility((laQuanTri || laDieuHanh) ? View.VISIBLE : View.GONE);
        btnBaoCao.setVisibility(laQuanTri ? View.VISIBLE : View.GONE);

        findViewById(R.id.btnRefreshDashboard).setOnClickListener(v -> taiThongKeNhanh());

        View.OnClickListener xacNhanDangXuat = v -> new AlertDialog.Builder(this)
                .setTitle("Đăng xuất")
                .setMessage("Bạn muốn đăng xuất khỏi tài khoản " + TokenStore.layHoTen(this) + "?")
                .setPositiveButton("Đăng xuất", (d, w) -> {
                    TokenStore.xoaPhien(this);
                    startActivity(new Intent(this, LoginActivity.class));
                    finish();
                })
                .setNegativeButton("Hủy", null)
                .show();

        findViewById(R.id.btnDoiMatKhau).setOnClickListener(v -> moDialogDoiMatKhau());
        findViewById(R.id.btnLogout).setOnClickListener(xacNhanDangXuat);
        findViewById(R.id.btnLogoutTop).setOnClickListener(xacNhanDangXuat);
    }

    private void moDialogDoiMatKhau() {
        View view = LayoutInflater.from(this).inflate(R.layout.dialog_doi_mat_khau, null);
        TextInputEditText edtCu = view.findViewById(R.id.edtDmkCu);
        TextInputEditText edtMoi = view.findViewById(R.id.edtDmkMoi);
        TextInputEditText edtXacNhan = view.findViewById(R.id.edtDmkXacNhan);

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle("Đổi Mật Khẩu Tài Khoản")
                .setView(view)
                .setPositiveButton("Cập Nhật", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> {
            Button btnSave = dialog.getButton(AlertDialog.BUTTON_POSITIVE);
            btnSave.setOnClickListener(v -> {
                String cu = edtCu.getText() != null ? edtCu.getText().toString() : "";
                String moi = edtMoi.getText() != null ? edtMoi.getText().toString() : "";
                String xacNhan = edtXacNhan.getText() != null ? edtXacNhan.getText().toString() : "";

                if (cu.isEmpty()) {
                    edtCu.setError("Vui lòng nhập mật khẩu hiện tại");
                    edtCu.requestFocus();
                    return;
                }
                if (ValidateUtil.kiemTraMatKhau(moi) != null) {
                    edtMoi.setError("Mật khẩu mới phải >= 8 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt");
                    edtMoi.requestFocus();
                    return;
                }
                if (cu.equals(moi)) {
                    edtMoi.setError("Mật khẩu mới phải khác mật khẩu hiện tại");
                    edtMoi.requestFocus();
                    return;
                }
                if (!moi.equals(xacNhan)) {
                    edtXacNhan.setError("Mật khẩu nhập lại không khớp");
                    edtXacNhan.requestFocus();
                    return;
                }

                btnSave.setEnabled(false);
                btnSave.setText("Đang lưu...");
                Map<String, String> body = new HashMap<>();
                body.put("matKhauCu", cu);
                body.put("matKhauMoi", moi);

                ApiClient.get(this).doiMatKhau(body).enqueue(new Callback<Map<String, Object>>() {
                    @Override
                    public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                        btnSave.setEnabled(true);
                        btnSave.setText("Cập Nhật");
                        if (res.isSuccessful()) {
                            dialog.dismiss();
                            Toast.makeText(MainActivity.this, "Đổi mật khẩu thành công!", Toast.LENGTH_LONG).show();
                        } else {
                            if (ApiHelper.xuLyNeuHetPhien(MainActivity.this, res)) {
                                dialog.dismiss();
                                return;
                            }
                            Toast.makeText(MainActivity.this, ApiHelper.parseLoi(res, "Đổi mật khẩu thất bại"), Toast.LENGTH_LONG).show();
                        }
                    }

                    @Override
                    public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                        btnSave.setEnabled(true);
                        btnSave.setText("Cập Nhật");
                        Toast.makeText(MainActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
                    }
                });
            });
        });

        dialog.show();
    }

    @Override
    protected void onResume() {
        super.onResume();
        taiThongKeNhanh();
    }

    private String layChuCaiDau(String hoTen) {
        String[] parts = hoTen.trim().split("\\s+");
        if (parts.length == 0 || parts[0].isEmpty()) return "AD";
        if (parts.length == 1) return parts[0].substring(0, Math.min(2, parts[0].length())).toUpperCase(Locale.ROOT);
        char first = parts[0].charAt(0);
        char last = parts[parts.length - 1].charAt(0);
        return ("" + first + last).toUpperCase(Locale.ROOT);
    }

    private void taiThongKeNhanh() {
        boolean laQuanTri = vaiTro == null || vaiTro.isEmpty() || "QUAN_TRI".equals(vaiTro);

        // Tải số liệu đơn đặt chỗ (dùng cho cả QUAN_TRI và DIEU_HANH)
        ApiClient.get(this).layDanhSachDatCho(null, null).enqueue(new Callback<List<DatChoItem>>() {
            @Override
            public void onResponse(Call<List<DatChoItem>> call, Response<List<DatChoItem>> res) {
                if (res.isSuccessful() && res.body() != null) {
                    List<DatChoItem> list = res.body();
                    if (laQuanTri) {
                        tvKpi2Label.setText("Đơn Đặt Chỗ");
                        tvKpi2Value.setText(String.valueOf(list.size()));
                    } else {
                        int choDi = 0;
                        int daCheckIn = 0;
                        for (DatChoItem item : list) {
                            if ("DA_CHECKIN".equals(item.trangThai)) {
                                daCheckIn++;
                            } else if ("DA_DAT".equals(item.trangThai) || "DA_XAC_NHAN".equals(item.trangThai)) {
                                choDi++;
                            }
                        }
                        tvKpi1Label.setText("Tổng Đơn");
                        tvKpi1Value.setText(String.valueOf(list.size()));
                        tvKpi2Label.setText("Chờ Check-in");
                        tvKpi2Value.setText(String.valueOf(choDi));
                        tvKpi3Label.setText("Đã Lên Xe");
                        tvKpi3Value.setText(String.valueOf(daCheckIn));
                    }
                }
            }

            @Override
            public void onFailure(Call<List<DatChoItem>> call, Throwable t) {
                Log.w(TAG, "Khong tai duoc KPI dat cho", t);
            }
        });

        if (laQuanTri) {
            ApiClient.get(this).layBaoCaoLapDay().enqueue(new Callback<Map<String, Object>>() {
                @Override
                public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                    if (res.isSuccessful() && res.body() != null) {
                        Object tqObj = res.body().get("tongQuan");
                        if (tqObj instanceof Map) {
                            Map<String, Object> tq = (Map<String, Object>) tqObj;
                            Object soTour = tq.get("tongSoTour");
                            Object tyLe = tq.get("tyLeLapDayTrungBinh");
                            if (soTour instanceof Number) {
                                tvKpi1Label.setText("Tổng Tour");
                                tvKpi1Value.setText(String.valueOf(((Number) soTour).intValue()));
                            }
                            if (tyLe instanceof Number) {
                                DecimalFormat df = new DecimalFormat("0.0");
                                tvKpi3Label.setText("Lấp Đầy TB");
                                tvKpi3Value.setText(df.format(((Number) tyLe).doubleValue()) + "%");
                            }
                        }
                    }
                }

                @Override
                public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                    Log.w(TAG, "Khong tai duoc KPI bao cao", t);
                }
            });
        }
    }
}
