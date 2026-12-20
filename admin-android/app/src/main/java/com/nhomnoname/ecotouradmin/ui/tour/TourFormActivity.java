package com.nhomnoname.ecotouradmin.ui.tour;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Base64;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import com.google.android.material.snackbar.Snackbar;
import com.google.android.material.textfield.TextInputEditText;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.models.DiemDen;
import com.nhomnoname.ecotouradmin.models.LichTrinhItem;
import com.nhomnoname.ecotouradmin.models.Tour;
import com.nhomnoname.ecotouradmin.utils.ImageLoader;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class TourFormActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";

    private static final String KEY_TEN = "STATE_TEN_TOUR";
    private static final String KEY_SO_NGAY = "STATE_SO_NGAY";
    private static final String KEY_GIA_NL = "STATE_GIA_NL";
    private static final String KEY_GIA_TE = "STATE_GIA_TE";
    private static final String KEY_ANH_URL = "STATE_ANH_URL";
    private static final String KEY_MO_TA = "STATE_MO_TA";
    private static final String KEY_TRANG_THAI_IDX = "STATE_TRANG_THAI_IDX";

    private View rootTourForm;
    private TextView tvFormTitle, tvPreviewStatus, tvLichTrinhCount, tvLichTrinhEmpty, tvDanhGiaSummary;
    private TextInputEditText edtTenTour, edtSoNgay, edtGiaNguoiLon, edtGiaTreEm, edtAnhUrl, edtMoTa;
    private Spinner spnTrangThaiTour;
    private FrameLayout frameTourPreview;
    private ImageView imgTourPreview;
    private ProgressBar progressSaveTour, progressLichTrinh, progressDanhGia;
    private Button btnSaveTour, btnXemTatCaDanhGia, btnChonAnhTuMay;
    private View cardLichTrinhSection, cardDanhGiaSection;
    private LinearLayout layoutLichTrinhContainer, layoutDanhGiaContainer;

    private Tour editingTour = null;
    private boolean dangTaiAnhLen = false;
    private final List<LichTrinhItem> danhSachLichTrinh = new ArrayList<>();
    private final List<DiemDen> danhSachDiemDen = new ArrayList<>();
    private final List<Map<String, Object>> danhSachDanhGia = new ArrayList<>();
    private final ExecutorService imageExecutor = Executors.newSingleThreadExecutor();
    private final OkHttpClient imageClient = new OkHttpClient();

    private final ActivityResultLauncher<String> chonAnhLauncher =
            registerForActivityResult(new ActivityResultContracts.GetContent(), uri -> {
                if (uri != null) {
                    xuLyTaiAnhTuThietBi(uri);
                }
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_tour_form);

        rootTourForm = findViewById(R.id.rootTourForm);
        tvFormTitle = findViewById(R.id.tvFormTitle);
        edtTenTour = findViewById(R.id.edtTenTour);
        edtSoNgay = findViewById(R.id.edtSoNgay);
        edtGiaNguoiLon = findViewById(R.id.edtGiaNguoiLon);
        edtGiaTreEm = findViewById(R.id.edtGiaTreEm);
        edtAnhUrl = findViewById(R.id.edtAnhUrl);
        edtMoTa = findViewById(R.id.edtMoTa);
        spnTrangThaiTour = findViewById(R.id.spnTrangThaiTour);
        frameTourPreview = findViewById(R.id.frameTourPreview);
        imgTourPreview = findViewById(R.id.imgTourPreview);
        tvPreviewStatus = findViewById(R.id.tvPreviewStatus);
        progressSaveTour = findViewById(R.id.progressSaveTour);
        btnSaveTour = findViewById(R.id.btnSaveTour);
        btnChonAnhTuMay = findViewById(R.id.btnChonAnhTuMay);

        cardLichTrinhSection = findViewById(R.id.cardLichTrinhSection);
        tvLichTrinhCount = findViewById(R.id.tvLichTrinhCount);
        progressLichTrinh = findViewById(R.id.progressLichTrinh);
        tvLichTrinhEmpty = findViewById(R.id.tvLichTrinhEmpty);
        layoutLichTrinhContainer = findViewById(R.id.layoutLichTrinhContainer);

        cardDanhGiaSection = findViewById(R.id.cardDanhGiaSection);
        tvDanhGiaSummary = findViewById(R.id.tvDanhGiaSummary);
        progressDanhGia = findViewById(R.id.progressDanhGia);
        layoutDanhGiaContainer = findViewById(R.id.layoutDanhGiaContainer);
        btnXemTatCaDanhGia = findViewById(R.id.btnXemTatCaDanhGia);

        String[] trangThaiLabels = new String[] {
            "Đang hoạt động (HOAT_DONG)",
            "Tạm ngưng (TAM_NGUNG)"
        };
        spnTrangThaiTour.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, trangThaiLabels));

        findViewById(R.id.btnBackTourForm).setOnClickListener(v -> finish());
        btnChonAnhTuMay.setOnClickListener(v -> {
            if (!dangTaiAnhLen) {
                chonAnhLauncher.launch("image/*");
            }
        });
        findViewById(R.id.btnPreviewAnh).setOnClickListener(v -> taiAnhXemTruoc());
        findViewById(R.id.btnThemMocLichTrinh).setOnClickListener(v -> hienDialogLichTrinh(null));
        btnXemTatCaDanhGia.setOnClickListener(v -> hienTatCaDanhGia());

        if (getIntent().hasExtra("EXTRA_TOUR")) {
            editingTour = (Tour) getIntent().getSerializableExtra("EXTRA_TOUR");
            if (editingTour != null) {
                tvFormTitle.setText("Chỉnh Sửa Tour #" + editingTour.id);
                edtTenTour.setText(editingTour.ten);
                edtSoNgay.setText(String.valueOf(editingTour.soNgay));
                edtGiaNguoiLon.setText(String.valueOf((long) editingTour.giaNguoiLon));
                edtGiaTreEm.setText(String.valueOf((long) editingTour.giaTreEm));
                edtAnhUrl.setText(editingTour.anhUrl);
                edtMoTa.setText(editingTour.moTa);
                spnTrangThaiTour.setSelection("TAM_NGUNG".equalsIgnoreCase(editingTour.trangThai) ? 1 : 0);

                taiAnhXemTruoc();
                cardLichTrinhSection.setVisibility(View.VISIBLE);
                cardDanhGiaSection.setVisibility(View.VISIBLE);
                taiDanhMucDiemDen();
                taiLichTrinhTour();
                taiDanhGiaTour();
            }
        }

        if (savedInstanceState != null) {
            edtTenTour.setText(savedInstanceState.getString(KEY_TEN, ""));
            edtSoNgay.setText(savedInstanceState.getString(KEY_SO_NGAY, ""));
            edtGiaNguoiLon.setText(savedInstanceState.getString(KEY_GIA_NL, ""));
            edtGiaTreEm.setText(savedInstanceState.getString(KEY_GIA_TE, ""));
            edtAnhUrl.setText(savedInstanceState.getString(KEY_ANH_URL, ""));
            edtMoTa.setText(savedInstanceState.getString(KEY_MO_TA, ""));
            spnTrangThaiTour.setSelection(savedInstanceState.getInt(KEY_TRANG_THAI_IDX, 0));
            taiAnhXemTruoc();
        }

        btnSaveTour.setOnClickListener(v -> xuLyLuuTour());
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        imageExecutor.shutdownNow();
    }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        outState.putString(KEY_TEN, edtTenTour.getText() != null ? edtTenTour.getText().toString() : "");
        outState.putString(KEY_SO_NGAY, edtSoNgay.getText() != null ? edtSoNgay.getText().toString() : "");
        outState.putString(KEY_GIA_NL, edtGiaNguoiLon.getText() != null ? edtGiaNguoiLon.getText().toString() : "");
        outState.putString(KEY_GIA_TE, edtGiaTreEm.getText() != null ? edtGiaTreEm.getText().toString() : "");
        outState.putString(KEY_ANH_URL, edtAnhUrl.getText() != null ? edtAnhUrl.getText().toString() : "");
        outState.putString(KEY_MO_TA, edtMoTa.getText() != null ? edtMoTa.getText().toString() : "");
        outState.putInt(KEY_TRANG_THAI_IDX, spnTrangThaiTour.getSelectedItemPosition());
    }

    private void taiAnhXemTruoc() {
        String url = edtAnhUrl.getText() != null ? edtAnhUrl.getText().toString().trim() : "";
        if (url.isEmpty()) {
            frameTourPreview.setVisibility(View.GONE);
            return;
        }
        frameTourPreview.setVisibility(View.VISIBLE);
        imgTourPreview.setImageBitmap(null);
        tvPreviewStatus.setVisibility(View.VISIBLE);
        tvPreviewStatus.setText("Đang tải ảnh xem trước...");

        imageExecutor.execute(() -> {
            Bitmap bmp = null;
            try {
                Request req = new Request.Builder().url(url).build();
                try (okhttp3.Response res = imageClient.newCall(req).execute()) {
                    if (res.isSuccessful() && res.body() != null) {
                        try (InputStream is = res.body().byteStream()) {
                            bmp = BitmapFactory.decodeStream(is);
                        }
                    }
                }
            } catch (Exception e) {
                Log.w(TAG, "Loi tai anh xem truoc: " + url, e);
            }

            final Bitmap finalBmp = bmp;
            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed()) return;
                if (finalBmp != null) {
                    imgTourPreview.setImageBitmap(finalBmp);
                    tvPreviewStatus.setVisibility(View.GONE);
                } else {
                    tvPreviewStatus.setVisibility(View.VISIBLE);
                    tvPreviewStatus.setText("Không tải được ảnh từ URL này");
                }
            });
        });
    }

    private void xuLyTaiAnhTuThietBi(Uri uri) {
        dangTaiAnhLen = true;
        btnChonAnhTuMay.setEnabled(false);
        btnChonAnhTuMay.setText("Đang tải ảnh...");
        btnSaveTour.setEnabled(false);
        frameTourPreview.setVisibility(View.VISIBLE);
        tvPreviewStatus.setVisibility(View.VISIBLE);
        tvPreviewStatus.setText("Đang nén và tải ảnh lên máy chủ...");

        imageExecutor.execute(() -> {
            Bitmap scaledBmp = null;
            String base64 = null;
            try {
                BitmapFactory.Options bounds = new BitmapFactory.Options();
                bounds.inJustDecodeBounds = true;
                try (InputStream is = getContentResolver().openInputStream(uri)) {
                    if (is != null) BitmapFactory.decodeStream(is, null, bounds);
                }

                int maxDim = 1024;
                int sample = 1;
                while (bounds.outWidth / sample > maxDim * 2 || bounds.outHeight / sample > maxDim * 2) {
                    sample *= 2;
                }

                BitmapFactory.Options decodeOpts = new BitmapFactory.Options();
                decodeOpts.inSampleSize = sample;
                Bitmap raw;
                try (InputStream is = getContentResolver().openInputStream(uri)) {
                    raw = is != null ? BitmapFactory.decodeStream(is, null, decodeOpts) : null;
                }
                if (raw != null) {
                    int w = raw.getWidth();
                    int h = raw.getHeight();
                    if (w > maxDim || h > maxDim) {
                        float ratio = Math.min((float) maxDim / w, (float) maxDim / h);
                        scaledBmp = Bitmap.createScaledBitmap(
                                raw,
                                Math.max(1, Math.round(w * ratio)),
                                Math.max(1, Math.round(h * ratio)),
                                true
                        );
                        if (scaledBmp != raw) raw.recycle();
                    } else {
                        scaledBmp = raw;
                    }

                    ByteArrayOutputStream baos = new ByteArrayOutputStream();
                    scaledBmp.compress(Bitmap.CompressFormat.JPEG, 82, baos);
                    base64 = Base64.encodeToString(baos.toByteArray(), Base64.NO_WRAP);
                }
            } catch (Exception e) {
                Log.e(TAG, "Loi doc/nen anh tu thiet bi", e);
            }

            final Bitmap previewBmp = scaledBmp;
            final String encoded = base64;
            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed()) return;
                if (previewBmp == null || encoded == null || encoded.isEmpty()) {
                    dangTaiAnhLen = false;
                    btnChonAnhTuMay.setEnabled(true);
                    btnChonAnhTuMay.setText("Chọn ảnh từ máy");
                    btnSaveTour.setEnabled(true);
                    tvPreviewStatus.setText("Không đọc được file ảnh này");
                    Toast.makeText(this, "Không thể đọc file ảnh đã chọn", Toast.LENGTH_SHORT).show();
                    return;
                }

                imgTourPreview.setImageBitmap(previewBmp);
                Map<String, Object> payload = new HashMap<>();
                payload.put("dataBase64", encoded);
                payload.put("mimeType", "image/jpeg");
                payload.put("tenFile", "tour_" + System.currentTimeMillis() + ".jpg");

                ApiClient.get(this).taiAnhLen(payload).enqueue(new Callback<Map<String, Object>>() {
                    @Override
                    public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                        dangTaiAnhLen = false;
                        btnChonAnhTuMay.setEnabled(true);
                        btnChonAnhTuMay.setText("Chọn ảnh từ máy");
                        btnSaveTour.setEnabled(true);

                        if (res.isSuccessful() && res.body() != null) {
                            Object urlObj = res.body().get("url");
                            if (urlObj == null) urlObj = res.body().get("anh_url");
                            String uploadedUrl = urlObj != null ? String.valueOf(urlObj) : "";
                            if (!uploadedUrl.isEmpty()) {
                                edtAnhUrl.setText(uploadedUrl);
                                ImageLoader.luuCache(uploadedUrl, previewBmp);
                                tvPreviewStatus.setVisibility(View.GONE);
                                Snackbar.make(rootTourForm, "Tải ảnh lên thành công! Bấm Lưu để áp dụng cho tour.", Snackbar.LENGTH_SHORT).show();
                                return;
                            }
                        }
                        if (ApiHelper.xuLyNeuHetPhien(TourFormActivity.this, res)) return;
                        tvPreviewStatus.setText("Tải ảnh lên thất bại");
                        Toast.makeText(TourFormActivity.this, ApiHelper.parseLoi(res, "Tải ảnh lên thất bại"), Toast.LENGTH_LONG).show();
                    }

                    @Override
                    public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                        dangTaiAnhLen = false;
                        btnChonAnhTuMay.setEnabled(true);
                        btnChonAnhTuMay.setText("Chọn ảnh từ máy");
                        btnSaveTour.setEnabled(true);
                        tvPreviewStatus.setText("Lỗi mạng khi tải ảnh lên");
                        Toast.makeText(TourFormActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_LONG).show();
                    }
                });
            });
        });
    }

    private void xuLyLuuTour() {
        String ten = edtTenTour.getText() != null ? edtTenTour.getText().toString().trim() : "";
        String soNgayStr = edtSoNgay.getText() != null ? edtSoNgay.getText().toString().trim() : "";
        String giaNLStr = edtGiaNguoiLon.getText() != null ? edtGiaNguoiLon.getText().toString().trim() : "";
        String giaTEStr = edtGiaTreEm.getText() != null ? edtGiaTreEm.getText().toString().trim() : "";
        String anhUrl = edtAnhUrl.getText() != null ? edtAnhUrl.getText().toString().trim() : "";
        String moTa = edtMoTa.getText() != null ? edtMoTa.getText().toString().trim() : "";

        if (TextUtils.isEmpty(ten)) {
            edtTenTour.setError("Vui lòng nhập tên tour du lịch");
            edtTenTour.requestFocus();
            return;
        }

        int soNgay;
        try {
            soNgay = Integer.parseInt(soNgayStr);
            if (soNgay <= 0) {
                edtSoNgay.setError("Số ngày phải lớn hơn 0");
                return;
            }
        } catch (NumberFormatException e) {
            edtSoNgay.setError("Số ngày không hợp lệ");
            return;
        }

        double giaNL;
        double giaTE;
        try {
            giaNL = Double.parseDouble(giaNLStr);
            giaTE = TextUtils.isEmpty(giaTEStr) ? 0 : Double.parseDouble(giaTEStr);
            if (giaNL < 0 || giaTE < 0) {
                edtGiaNguoiLon.setError("Giá vé không được âm");
                return;
            }
        } catch (NumberFormatException e) {
            edtGiaNguoiLon.setError("Giá vé không hợp lệ");
            return;
        }

        String trangThai = spnTrangThaiTour.getSelectedItemPosition() == 1 ? "TAM_NGUNG" : "HOAT_DONG";

        Map<String, Object> body = new HashMap<>();
        body.put("ten", ten);
        body.put("so_ngay", soNgay);
        body.put("gia_nguoi_lon", giaNL);
        body.put("gia_tre_em", giaTE);
        body.put("anh_url", anhUrl);
        body.put("mo_ta", moTa);
        if (editingTour != null) {
            body.put("trang_thai", trangThai);
        }

        progressSaveTour.setVisibility(View.VISIBLE);
        btnSaveTour.setEnabled(false);

        Callback<Map<String, Object>> callback = new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressSaveTour.setVisibility(View.GONE);
                btnSaveTour.setEnabled(true);

                if (response.isSuccessful()) {
                    Toast.makeText(TourFormActivity.this, "Lưu thông tin tour thành công!", Toast.LENGTH_SHORT).show();
                    finish();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(TourFormActivity.this, response)) return;
                    Toast.makeText(TourFormActivity.this, ApiHelper.parseLoi(response, "Lưu thất bại. Mã lỗi: " + response.code()), Toast.LENGTH_LONG).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressSaveTour.setVisibility(View.GONE);
                btnSaveTour.setEnabled(true);
                Toast.makeText(TourFormActivity.this, "Lỗi kết nối: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        };

        if (editingTour == null) {
            ApiClient.get(this).themTour(body).enqueue(callback);
        } else {
            ApiClient.get(this).capNhatTour(editingTour.id, body).enqueue(callback);
        }
    }

    // =========================================================================
    // QUẢN LÝ LỊCH TRÌNH CHI TIẾT CỦA TOUR
    // =========================================================================

    private void taiDanhMucDiemDen() {
        ApiClient.get(this).layDanhSachDiemDen().enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                if (response.isSuccessful() && response.body() != null && response.body().get("duLieu") != null) {
                    Gson gson = new Gson();
                    DiemDen[] arr = gson.fromJson(gson.toJson(response.body().get("duLieu")), DiemDen[].class);
                    danhSachDiemDen.clear();
                    if (arr != null) {
                        for (DiemDen d : arr) {
                            danhSachDiemDen.add(d);
                        }
                    }
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                Log.w(TAG, "Khong tai duoc danh muc diem den", t);
            }
        });
    }

    private void taiLichTrinhTour() {
        if (editingTour == null) return;
        progressLichTrinh.setVisibility(View.VISIBLE);
        tvLichTrinhEmpty.setVisibility(View.GONE);

        ApiClient.get(this).layLichTrinhTour(editingTour.id).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> response) {
                progressLichTrinh.setVisibility(View.GONE);
                if (response.isSuccessful() && response.body() != null && response.body().get("duLieu") != null) {
                    Gson gson = new Gson();
                    LichTrinhItem[] arr = gson.fromJson(gson.toJson(response.body().get("duLieu")), LichTrinhItem[].class);
                    danhSachLichTrinh.clear();
                    if (arr != null) {
                        for (LichTrinhItem lt : arr) {
                            danhSachLichTrinh.add(lt);
                        }
                    }
                    renderDanhSachLichTrinh();
                } else {
                    tvLichTrinhCount.setText("Không tải được lịch trình (" + response.code() + ")");
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressLichTrinh.setVisibility(View.GONE);
                tvLichTrinhCount.setText("Lỗi mạng khi tải lịch trình");
            }
        });
    }

    private void renderDanhSachLichTrinh() {
        layoutLichTrinhContainer.removeAllViews();
        tvLichTrinhCount.setText("Hiện có " + danhSachLichTrinh.size() + " mốc hoạt động");
        if (danhSachLichTrinh.isEmpty()) {
            tvLichTrinhEmpty.setVisibility(View.VISIBLE);
            return;
        }
        tvLichTrinhEmpty.setVisibility(View.GONE);
        LayoutInflater inflater = LayoutInflater.from(this);

        for (LichTrinhItem lt : danhSachLichTrinh) {
            View row = inflater.inflate(R.layout.item_lich_trinh_admin, layoutLichTrinhContainer, false);
            TextView tvTime = row.findViewById(R.id.tvLtBadgeTime);
            TextView tvDiem = row.findViewById(R.id.tvLtDiemDen);
            TextView tvHoatDong = row.findViewById(R.id.tvLtHoatDong);

            tvTime.setText("Ngày " + lt.ngayThu + " (#" + lt.thuTu + ") • " + lt.gio);
            if (lt.tenDiemDen != null && !lt.tenDiemDen.trim().isEmpty()) {
                tvDiem.setVisibility(View.VISIBLE);
                tvDiem.setText(lt.tenDiemDen);
            } else {
                tvDiem.setVisibility(View.GONE);
            }
            tvHoatDong.setText(lt.hoatDong);

            row.findViewById(R.id.btnLtSua).setOnClickListener(v -> hienDialogLichTrinh(lt));
            row.findViewById(R.id.btnLtXoa).setOnClickListener(v -> xacNhanXoaLichTrinh(lt));
            layoutLichTrinhContainer.addView(row);
        }
    }

    private void hienDialogLichTrinh(LichTrinhItem suaItem) {
        if (editingTour == null) return;
        View dialogView = LayoutInflater.from(this).inflate(R.layout.dialog_lich_trinh_form, null);
        Spinner spnNgay = dialogView.findViewById(R.id.spnLtNgayThu);
        TextInputEditText edtThuTu = dialogView.findViewById(R.id.edtLtThuTu);
        TextInputEditText edtGio = dialogView.findViewById(R.id.edtLtGio);
        Spinner spnDiem = dialogView.findViewById(R.id.spnLtDiemDen);
        TextInputEditText edtHoatDong = dialogView.findViewById(R.id.edtLtHoatDong);

        int maxNgay = Math.max(1, editingTour.soNgay);
        try {
            String soNgayInput = edtSoNgay.getText() != null ? edtSoNgay.getText().toString().trim() : "";
            if (!soNgayInput.isEmpty()) {
                maxNgay = Math.max(1, Integer.parseInt(soNgayInput));
            }
        } catch (NumberFormatException ignored) {}

        List<String> ngayLabels = new ArrayList<>();
        for (int n = 1; n <= maxNgay; n++) {
            ngayLabels.add("Ngày " + n);
        }
        spnNgay.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, ngayLabels));

        List<String> diemLabels = new ArrayList<>();
        diemLabels.add("-- Không gắn điểm đến --");
        int selectedDiemIdx = 0;
        for (int i = 0; i < danhSachDiemDen.size(); i++) {
            DiemDen dd = danhSachDiemDen.get(i);
            diemLabels.add(dd.ten + " (" + dd.khuVuc + ")");
            if (suaItem != null && suaItem.diemDenId != null && suaItem.diemDenId == dd.id) {
                selectedDiemIdx = i + 1;
            }
        }
        spnDiem.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, diemLabels));
        spnDiem.setSelection(selectedDiemIdx);

        if (suaItem != null) {
            spnNgay.setSelection(Math.max(0, Math.min(maxNgay - 1, suaItem.ngayThu - 1)));
            edtThuTu.setText(String.valueOf(suaItem.thuTu));
            edtGio.setText(suaItem.gio);
            edtHoatDong.setText(suaItem.hoatDong);
        } else {
            edtThuTu.setText(String.valueOf(danhSachLichTrinh.size() + 1));
        }

        new AlertDialog.Builder(this)
                .setTitle(suaItem == null ? "Thêm Mốc Lịch Trình" : "Chỉnh Sửa Mốc Lịch Trình")
                .setView(dialogView)
                .setPositiveButton("Lưu mốc", (d, w) -> {
                    int ngayThu = spnNgay.getSelectedItemPosition() + 1;
                    int thuTu = 1;
                    try {
                        String tt = edtThuTu.getText() != null ? edtThuTu.getText().toString().trim() : "";
                        if (!tt.isEmpty()) thuTu = Math.max(1, Integer.parseInt(tt));
                    } catch (NumberFormatException ignored) {}

                    String gio = edtGio.getText() != null ? edtGio.getText().toString().trim() : "";
                    String hoatDong = edtHoatDong.getText() != null ? edtHoatDong.getText().toString().trim() : "";
                    if (gio.isEmpty() || hoatDong.isEmpty()) {
                        Toast.makeText(this, "Vui lòng nhập đầy đủ Khung giờ và Hoạt động!", Toast.LENGTH_SHORT).show();
                        return;
                    }

                    Integer diemDenId = null;
                    int dIdx = spnDiem.getSelectedItemPosition();
                    if (dIdx > 0 && dIdx - 1 < danhSachDiemDen.size()) {
                        diemDenId = danhSachDiemDen.get(dIdx - 1).id;
                    }

                    luuMocLichTrinh(suaItem, ngayThu, thuTu, gio, hoatDong, diemDenId);
                })
                .setNegativeButton("Hủy", null)
                .show();
    }

    private void luuMocLichTrinh(LichTrinhItem suaItem, int ngayThu, int thuTu, String gio, String hoatDong, Integer diemDenId) {
        Map<String, Object> body = new HashMap<>();
        body.put("ngay_thu", ngayThu);
        body.put("thu_tu", thuTu);
        body.put("gio", gio);
        body.put("hoat_dong", hoatDong);
        body.put("diem_den_id", diemDenId);

        progressLichTrinh.setVisibility(View.VISIBLE);
        Callback<Map<String, Object>> cb = new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                progressLichTrinh.setVisibility(View.GONE);
                if (res.isSuccessful()) {
                    Snackbar.make(rootTourForm, "Đã lưu mốc lịch trình!", Snackbar.LENGTH_SHORT).show();
                    taiLichTrinhTour();
                } else {
                    Toast.makeText(TourFormActivity.this, "Lưu lịch trình thất bại (" + res.code() + ")", Toast.LENGTH_SHORT).show();
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressLichTrinh.setVisibility(View.GONE);
                Toast.makeText(TourFormActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_SHORT).show();
            }
        };

        if (suaItem == null) {
            ApiClient.get(this).themLichTrinh(editingTour.id, body).enqueue(cb);
        } else {
            ApiClient.get(this).capNhatLichTrinh(suaItem.id, body).enqueue(cb);
        }
    }

    private void xacNhanXoaLichTrinh(LichTrinhItem lt) {
        new AlertDialog.Builder(this)
                .setTitle("Xác nhận xóa mốc lịch trình")
                .setMessage("Xóa mốc \"" + lt.gio + "\"?\n" + lt.hoatDong)
                .setPositiveButton("Xóa", (d, w) -> {
                    progressLichTrinh.setVisibility(View.VISIBLE);
                    ApiClient.get(this).xoaLichTrinh(lt.id).enqueue(new Callback<Map<String, Object>>() {
                        @Override
                        public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                            progressLichTrinh.setVisibility(View.GONE);
                            if (res.isSuccessful()) {
                                Snackbar.make(rootTourForm, "Đã xóa mốc lịch trình", Snackbar.LENGTH_SHORT).show();
                                taiLichTrinhTour();
                            } else {
                                Toast.makeText(TourFormActivity.this, "Không thể xóa (" + res.code() + ")", Toast.LENGTH_SHORT).show();
                            }
                        }

                        @Override
                        public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                            progressLichTrinh.setVisibility(View.GONE);
                            Toast.makeText(TourFormActivity.this, "Lỗi mạng: " + t.getMessage(), Toast.LENGTH_SHORT).show();
                        }
                    });
                })
                .setNegativeButton("Hủy", null)
                .show();
    }

    // =========================================================================
    // XEM NHANH ĐÁNH GIÁ & REVIEW TỪ KHÁCH HÀNG
    // =========================================================================

    private void taiDanhGiaTour() {
        if (editingTour == null) return;
        progressDanhGia.setVisibility(View.VISIBLE);

        ApiClient.get(this).layDanhGiaTour(editingTour.id).enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                progressDanhGia.setVisibility(View.GONE);
                if (res.isSuccessful() && res.body() != null) {
                    Map<String, Object> body = res.body();
                    int tongLuot = 0;
                    double saoTour = editingTour.danhGiaSao;
                    double saoHdv = 5.0;

                    if (body.get("thongKe") instanceof Map) {
                        Map<String, Object> tk = (Map<String, Object>) body.get("thongKe");
                        if (tk.get("tongLuot") instanceof Number) tongLuot = ((Number) tk.get("tongLuot")).intValue();
                        if (tk.get("diemTrungBinhTour") instanceof Number) saoTour = ((Number) tk.get("diemTrungBinhTour")).doubleValue();
                        if (tk.get("diemTrungBinhHdv") instanceof Number) saoHdv = ((Number) tk.get("diemTrungBinhHdv")).doubleValue();
                    }

                    tvDanhGiaSummary.setText(String.format(Locale.US, "%.1f★ Tour • %.1f★ HDV (%d lượt đánh giá)", saoTour, saoHdv, tongLuot));

                    danhSachDanhGia.clear();
                    if (body.get("duLieu") instanceof List) {
                        List<Map<String, Object>> rows = (List<Map<String, Object>>) body.get("duLieu");
                        danhSachDanhGia.addAll(rows);
                    }
                    renderDanhSachDanhGia();
                } else {
                    tvDanhGiaSummary.setText(String.format(Locale.US, "%.1f★ (Không tải được danh sách chi tiết)", editingTour.danhGiaSao));
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                progressDanhGia.setVisibility(View.GONE);
                tvDanhGiaSummary.setText("Lỗi mạng khi tải đánh giá");
            }
        });
    }

    private void renderDanhSachDanhGia() {
        layoutDanhGiaContainer.removeAllViews();
        if (danhSachDanhGia.isEmpty()) {
            TextView tvEmpty = new TextView(this);
            tvEmpty.setText("Chưa có nhận xét nào từ khách hàng cho tour này.");
            tvEmpty.setTextColor(getResources().getColor(R.color.text_muted, null));
            tvEmpty.setTextSize(13f);
            layoutDanhGiaContainer.addView(tvEmpty);
            btnXemTatCaDanhGia.setVisibility(View.GONE);
            return;
        }

        int maxHien = Math.min(3, danhSachDanhGia.size());
        for (int i = 0; i < maxHien; i++) {
            Map<String, Object> dg = danhSachDanhGia.get(i);
            TextView tv = new TextView(this);
            tv.setPadding(24, 18, 24, 18);
            tv.setBackgroundColor(getResources().getColor(R.color.bg_canvas, null));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT);
            lp.bottomMargin = 16;
            tv.setLayoutParams(lp);
            tv.setText(dinhDangDongDanhGia(dg));
            tv.setTextColor(getResources().getColor(R.color.text_primary, null));
            tv.setTextSize(13f);
            layoutDanhGiaContainer.addView(tv);
        }

        if (danhSachDanhGia.size() > 3) {
            btnXemTatCaDanhGia.setVisibility(View.VISIBLE);
            btnXemTatCaDanhGia.setText("Xem tất cả " + danhSachDanhGia.size() + " đánh giá");
        } else {
            btnXemTatCaDanhGia.setVisibility(View.GONE);
        }
    }

    private void hienTatCaDanhGia() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < danhSachDanhGia.size(); i++) {
            if (i > 0) sb.append("\n──────────────────\n");
            sb.append(dinhDangDongDanhGia(danhSachDanhGia.get(i)));
        }
        new AlertDialog.Builder(this)
                .setTitle("Tất Cả Đánh Giá (" + danhSachDanhGia.size() + ")")
                .setMessage(sb.toString())
                .setPositiveButton("Đóng", null)
                .show();
    }

    private String dinhDangDongDanhGia(Map<String, Object> dg) {
        String khach = dg.get("ten_khach") != null ? String.valueOf(dg.get("ten_khach")) : "Khách hàng";
        int sao = dg.get("so_sao_tour") instanceof Number ? ((Number) dg.get("so_sao_tour")).intValue() : 5;
        int saoHdv = dg.get("so_sao_hdv") instanceof Number ? ((Number) dg.get("so_sao_hdv")).intValue() : 5;
        String noiDung = dg.get("noi_dung") != null ? String.valueOf(dg.get("noi_dung")) : "";
        return khach + " • " + sao + "★ Tour / " + saoHdv + "★ HDV\n" + noiDung;
    }
}
