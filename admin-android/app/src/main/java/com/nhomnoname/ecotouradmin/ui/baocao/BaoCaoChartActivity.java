package com.nhomnoname.ecotouradmin.ui.baocao;

import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.os.Bundle;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import com.github.mikephil.charting.charts.BarChart;
import com.github.mikephil.charting.charts.HorizontalBarChart;
import com.github.mikephil.charting.components.MarkerView;
import com.github.mikephil.charting.components.XAxis;
import com.github.mikephil.charting.components.YAxis;
import com.github.mikephil.charting.data.BarData;
import com.github.mikephil.charting.data.BarDataSet;
import com.github.mikephil.charting.data.BarEntry;
import com.github.mikephil.charting.data.Entry;
import com.github.mikephil.charting.formatter.IndexAxisValueFormatter;
import com.github.mikephil.charting.formatter.ValueFormatter;
import com.github.mikephil.charting.highlight.Highlight;
import com.github.mikephil.charting.utils.MPPointF;
import com.google.android.material.button.MaterialButtonToggleGroup;
import com.google.android.material.chip.Chip;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.api.ApiClient;
import com.nhomnoname.ecotouradmin.api.ApiHelper;
import com.nhomnoname.ecotouradmin.utils.BaoCaoUtil;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class BaoCaoChartActivity extends AppCompatActivity {
    public static final String TAG = "NhomNoName_Log";

    private HorizontalBarChart barChartTour;
    private BarChart barChartThang;
    private ProgressBar progressBaoCao;
    private View cardBaoCaoError;
    private TextView tvBaoCaoErrorMsg;
    private TextView tvReportTotalRevenue, tvReportRevenueSub;
    private TextView tvReportFillRate, tvReportFillSub;
    private TextView tvReportTotalGuests, tvReportGuestsSub;
    private TextView tvReportTotalRefund;
    private TextView tvChartTitle, tvChartHint, tvPeakMonthBadge, tvChartEmpty;
    private TextView tvBreakdownTitle, tvBreakdownCount;
    private View scrollTourChartControls;
    private Chip chipTop8, chipTatCaTour, chipSapXepLapDay;
    private LinearLayout layoutTourBreakdown;

    private final List<Map<String, Object>> dsTourGoc = new ArrayList<>();
    private final List<Map<String, Object>> dsThangGoc = new ArrayList<>();
    private double tongDoanhThuHeThong = 0d;

    private boolean cheDoTheoThang = false;
    private boolean hienTatCaTour = false;
    private boolean uuTienLapDay = false;
    private int pendingRequests = 0;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_bao_cao_chart);

        anhXaView();
        ganSuKien();
        taiDuLieuBieuDo();
    }

    private void anhXaView() {
        barChartTour = findViewById(R.id.barChartDoanhThu);
        barChartThang = findViewById(R.id.barChartTheoThang);
        progressBaoCao = findViewById(R.id.progressBaoCao);
        cardBaoCaoError = findViewById(R.id.cardBaoCaoError);
        tvBaoCaoErrorMsg = findViewById(R.id.tvBaoCaoErrorMsg);

        tvReportTotalRevenue = findViewById(R.id.tvReportTotalRevenue);
        tvReportRevenueSub = findViewById(R.id.tvReportRevenueSub);
        tvReportFillRate = findViewById(R.id.tvReportFillRate);
        tvReportFillSub = findViewById(R.id.tvReportFillSub);
        tvReportTotalGuests = findViewById(R.id.tvReportTotalGuests);
        tvReportGuestsSub = findViewById(R.id.tvReportGuestsSub);
        tvReportTotalRefund = findViewById(R.id.tvReportTotalRefund);

        tvChartTitle = findViewById(R.id.tvChartTitle);
        tvChartHint = findViewById(R.id.tvChartHint);
        tvPeakMonthBadge = findViewById(R.id.tvPeakMonthBadge);
        tvChartEmpty = findViewById(R.id.tvChartEmpty);
        tvBreakdownTitle = findViewById(R.id.tvBreakdownTitle);
        tvBreakdownCount = findViewById(R.id.tvBreakdownCount);

        scrollTourChartControls = findViewById(R.id.scrollTourChartControls);
        chipTop8 = findViewById(R.id.chipTop8);
        chipTatCaTour = findViewById(R.id.chipTatCaTour);
        chipSapXepLapDay = findViewById(R.id.chipSapXepLapDay);
        layoutTourBreakdown = findViewById(R.id.layoutTourBreakdown);
    }

    private void ganSuKien() {
        findViewById(R.id.btnBackBaoCao).setOnClickListener(v -> finish());
        findViewById(R.id.btnRefreshBaoCao).setOnClickListener(v -> taiDuLieuBieuDo());
        findViewById(R.id.btnThuLaiBaoCao).setOnClickListener(v -> taiDuLieuBieuDo());

        MaterialButtonToggleGroup toggleGroup = findViewById(R.id.toggleChartMode);
        toggleGroup.addOnButtonCheckedListener((group, checkedId, isChecked) -> {
            if (!isChecked) return;
            cheDoTheoThang = checkedId == R.id.btnModeTheoThang;
            capNhatGiaoDienBieuDo();
        });

        chipTop8.setOnClickListener(v -> {
            hienTatCaTour = false;
            chipTop8.setChecked(true);
            chipTatCaTour.setChecked(false);
            capNhatGiaoDienBieuDo();
        });

        chipTatCaTour.setOnClickListener(v -> {
            hienTatCaTour = true;
            chipTop8.setChecked(false);
            chipTatCaTour.setChecked(true);
            capNhatGiaoDienBieuDo();
        });

        chipSapXepLapDay.setOnClickListener(v -> {
            uuTienLapDay = chipSapXepLapDay.isChecked();
            capNhatGiaoDienBieuDo();
            hienThiDanhSachTour();
        });
    }

    private void taiDuLieuBieuDo() {
        progressBaoCao.setVisibility(View.VISIBLE);
        cardBaoCaoError.setVisibility(View.GONE);
        pendingRequests = 2;

        ApiClient.get(this).layBaoCaoLapDay().enqueue(new Callback<Map<String, Object>>() {
            @Override
            public void onResponse(Call<Map<String, Object>> call, Response<Map<String, Object>> res) {
                ketThucMotRequest();
                if (res.isSuccessful() && res.body() != null) {
                    Map<String, Object> body = res.body();
                    capNhatKpiTongQuan(body);
                    dsTourGoc.clear();
                    if (body.get("chiTiet") instanceof List) {
                        List<?> rawList = (List<?>) body.get("chiTiet");
                        for (Object item : rawList) {
                            if (item instanceof Map) {
                                dsTourGoc.add((Map<String, Object>) item);
                            }
                        }
                    }
                    capNhatGiaoDienBieuDo();
                    hienThiDanhSachTour();
                } else {
                    if (ApiHelper.xuLyNeuHetPhien(BaoCaoChartActivity.this, res)) return;
                    String msg = ApiHelper.parseLoi(res, "Không tải được báo cáo doanh thu");
                    hienThiLoiBaoCao(msg);
                }
            }

            @Override
            public void onFailure(Call<Map<String, Object>> call, Throwable t) {
                ketThucMotRequest();
                Log.e(TAG, "Loi mang khi tai bao cao lap day", t);
                hienThiLoiBaoCao("Lỗi kết nối máy chủ khi tải dữ liệu doanh thu");
            }
        });

        ApiClient.get(this).layBaoCaoMuaCaoDiem().enqueue(new Callback<List<Map<String, Object>>>() {
            @Override
            public void onResponse(Call<List<Map<String, Object>>> call, Response<List<Map<String, Object>>> res) {
                ketThucMotRequest();
                if (res.isSuccessful() && res.body() != null) {
                    dsThangGoc.clear();
                    dsThangGoc.addAll(res.body());
                    if (cheDoTheoThang) {
                        capNhatGiaoDienBieuDo();
                    }
                }
            }

            @Override
            public void onFailure(Call<List<Map<String, Object>>> call, Throwable t) {
                ketThucMotRequest();
                Log.w(TAG, "Khong tai duoc bao cao mua cao diem theo thang", t);
            }
        });
    }

    private void ketThucMotRequest() {
        pendingRequests = Math.max(0, pendingRequests - 1);
        if (pendingRequests == 0) {
            progressBaoCao.setVisibility(View.GONE);
        }
    }

    private void hienThiLoiBaoCao(String msg) {
        if (dsTourGoc.isEmpty()) {
            tvBaoCaoErrorMsg.setText(msg);
            cardBaoCaoError.setVisibility(View.VISIBLE);
        } else {
            Toast.makeText(this, msg, Toast.LENGTH_SHORT).show();
        }
    }

    private void capNhatKpiTongQuan(Map<String, Object> body) {
        Object tqObj = body.get("tongQuan");
        if (!(tqObj instanceof Map)) return;

        Map<String, Object> tq = (Map<String, Object>) tqObj;
        tongDoanhThuHeThong = BaoCaoUtil.docSo(tq, "tongDoanhThu");
        double tyLeLapDay = BaoCaoUtil.docSo(tq, "tyLeLapDayTrungBinh");
        double tongTienHoan = BaoCaoUtil.docSo(tq, "tongTienHoan");
        int tongTour = BaoCaoUtil.docSoNguyen(tq, "tongSoTour");
        int tongSuat = BaoCaoUtil.docSoNguyen(tq, "tongSoSuat");
        int tongCho = BaoCaoUtil.docSoNguyen(tq, "tongSoCho");
        int tongKhach = BaoCaoUtil.docSoNguyen(tq, "tongKhachDaDat");

        DecimalFormat pctDf = new DecimalFormat("0.0");
        tvReportTotalRevenue.setText(BaoCaoUtil.dinhDangTienDayDu(tongDoanhThuHeThong));
        tvReportRevenueSub.setText("Từ " + tongTour + " tour · " + tongSuat + " suất");

        tvReportFillRate.setText(pctDf.format(tyLeLapDay) + "%");
        tvReportFillSub.setText(tongKhach + " / " + tongCho + " chỗ đã đặt");

        tvReportTotalGuests.setText(tongKhach + " khách");
        tvReportGuestsSub.setText(tongCho > 0 ? ("Tổng sức chứa " + tongCho + " chỗ") : "Chưa có suất mở");

        tvReportTotalRefund.setText(BaoCaoUtil.dinhDangTienDayDu(tongTienHoan));
    }

    private List<Map<String, Object>> layDanhSachTourDaSapXep() {
        List<Map<String, Object>> sorted = new ArrayList<>(dsTourGoc);
        Collections.sort(sorted, (a, b) -> {
            if (uuTienLapDay) {
                int cmpPct = Double.compare(
                        BaoCaoUtil.docSo(b, "ty_le_lap_day_phan_tram"),
                        BaoCaoUtil.docSo(a, "ty_le_lap_day_phan_tram")
                );
                if (cmpPct != 0) return cmpPct;
            }
            return Double.compare(
                    BaoCaoUtil.docSo(b, "doanh_thu"),
                    BaoCaoUtil.docSo(a, "doanh_thu")
            );
        });
        return sorted;
    }

    private void capNhatGiaoDienBieuDo() {
        if (cheDoTheoThang) {
            tvChartTitle.setText("Xu Hướng Doanh Thu Theo Tháng");
            tvChartHint.setText("Vuốt ngang nếu có nhiều tháng · Chạm cột để xem chi tiết");
            scrollTourChartControls.setVisibility(View.GONE);
            barChartTour.setVisibility(View.GONE);
            veBieuDoTheoThang();
        } else {
            tvChartTitle.setText(uuTienLapDay
                    ? "Doanh Thu Tour (Ưu tiên Tỷ lệ lấp đầy)"
                    : "Doanh Thu Theo Từng Tour");
            tvChartHint.setText("Chạm vào thanh để xem tên đầy đủ, doanh thu & tỷ lệ lấp đầy");
            scrollTourChartControls.setVisibility(View.VISIBLE);
            tvPeakMonthBadge.setVisibility(View.GONE);
            barChartThang.setVisibility(View.GONE);
            veBieuDoTheoTour();
        }
    }

    private void veBieuDoTheoTour() {
        List<Map<String, Object>> sorted = layDanhSachTourDaSapXep();
        if (sorted.isEmpty()) {
            barChartTour.setVisibility(View.GONE);
            tvChartEmpty.setText("Chưa có dữ liệu tour để hiển thị biểu đồ.");
            tvChartEmpty.setVisibility(View.VISIBLE);
            return;
        }

        int limit = hienTatCaTour ? sorted.size() : Math.min(8, sorted.size());
        List<Map<String, Object>> display = sorted.subList(0, limit);

        tvChartEmpty.setVisibility(View.GONE);
        barChartTour.setVisibility(View.VISIBLE);

        // Chieu cao linh hoat theo so thanh de ten tour va gia tri khong bi de len nhau
        int heightPx = dpToPx(Math.max(250, display.size() * 44 + 54));
        ViewGroup.LayoutParams lp = barChartTour.getLayoutParams();
        if (lp.height != heightPx) {
            lp.height = heightPx;
            barChartTour.setLayoutParams(lp);
        }

        // HorizontalBarChart ve index 0 o duoi cung -> dao nguoc de hang #1 nam o tren cung
        List<BarEntry> entries = new ArrayList<>();
        List<String> labels = new ArrayList<>();
        List<Integer> colors = new ArrayList<>();

        int n = display.size();
        for (int i = 0; i < n; i++) {
            int rankIndex = n - 1 - i;
            Map<String, Object> row = display.get(rankIndex);
            double doanhThu = BaoCaoUtil.docSo(row, "doanh_thu");
            float doanhThuTrieu = (float) (doanhThu / 1_000_000d);

            entries.add(new BarEntry(i, doanhThuTrieu, row));

            String tenTour = BaoCaoUtil.docChuoi(row, "ten_tour", "Tour " + (rankIndex + 1));
            labels.add((rankIndex + 1) + ". " + BaoCaoUtil.rutGonTenTour(tenTour, 17));
            colors.add(layMauTheoThuHang(rankIndex, doanhThu));
        }

        BarDataSet dataSet = new BarDataSet(entries, "Doanh thu");
        dataSet.setColors(colors);
        dataSet.setAxisDependency(YAxis.AxisDependency.RIGHT);
        dataSet.setValueTextSize(10.5f);
        dataSet.setValueTextColor(Color.parseColor("#0F172A"));
        dataSet.setDrawValues(true);
        dataSet.setValueFormatter(new ValueFormatter() {
            @Override
            public String getBarLabel(BarEntry barEntry) {
                Object raw = barEntry.getData();
                if (raw instanceof Map) {
                    return BaoCaoUtil.dinhDangTienGon(BaoCaoUtil.docSo((Map<String, Object>) raw, "doanh_thu"));
                }
                return BaoCaoUtil.dinhDangTrucTrieu(barEntry.getY());
            }
        });

        BarData barData = new BarData(dataSet);
        barData.setBarWidth(0.58f);
        barChartTour.setData(barData);

        XAxis xAxis = barChartTour.getXAxis();
        xAxis.setValueFormatter(new IndexAxisValueFormatter(labels));
        xAxis.setPosition(XAxis.XAxisPosition.BOTTOM);
        xAxis.setGranularity(1f);
        xAxis.setGranularityEnabled(true);
        xAxis.setLabelCount(n);
        xAxis.setDrawGridLines(false);
        xAxis.setDrawAxisLine(true);
        xAxis.setAxisLineColor(Color.parseColor("#CBD5E1"));
        xAxis.setTextColor(Color.parseColor("#1E293B"));
        xAxis.setTextSize(10.5f);

        YAxis topAxis = barChartTour.getAxisLeft();
        topAxis.setEnabled(false);
        topAxis.setAxisMinimum(0f);
        topAxis.setSpaceTop(26f);

        YAxis bottomAxis = barChartTour.getAxisRight();
        bottomAxis.setEnabled(true);
        bottomAxis.setAxisMinimum(0f);
        bottomAxis.setSpaceTop(26f);
        bottomAxis.setTextColor(Color.parseColor("#64748B"));
        bottomAxis.setTextSize(10f);
        bottomAxis.setGridColor(Color.parseColor("#E2E8F0"));
        bottomAxis.enableGridDashedLine(8f, 6f, 0f);
        bottomAxis.setDrawAxisLine(false);
        bottomAxis.setValueFormatter(new ValueFormatter() {
            @Override
            public String getFormattedValue(float value) {
                return BaoCaoUtil.dinhDangTrucTrieu(value);
            }
        });

        barChartTour.getLegend().setEnabled(false);
        barChartTour.getDescription().setEnabled(false);
        barChartTour.setFitBars(true);
        barChartTour.setDrawValueAboveBar(true);
        barChartTour.setTouchEnabled(true);
        barChartTour.setDragEnabled(false);
        barChartTour.setScaleEnabled(false);
        barChartTour.setPinchZoom(false);
        barChartTour.setDoubleTapToZoomEnabled(false);
        barChartTour.setExtraOffsets(4f, 6f, 24f, 10f);
        ChartTooltipMarkerView marker = new ChartTooltipMarkerView(this, false);
        marker.setChartView(barChartTour);
        barChartTour.setMarker(marker);
        barChartTour.highlightValues(null);
        barChartTour.animateY(650);
        barChartTour.invalidate();
        Log.i(TAG, "Ve bieu do ngang doanh thu tour: " + n + " cot");
    }

    private void veBieuDoTheoThang() {
        if (dsThangGoc.isEmpty()) {
            barChartThang.setVisibility(View.GONE);
            tvPeakMonthBadge.setVisibility(View.GONE);
            tvChartEmpty.setText("Chưa có dữ liệu doanh thu theo tháng.");
            tvChartEmpty.setVisibility(View.VISIBLE);
            return;
        }

        tvChartEmpty.setVisibility(View.GONE);
        barChartThang.setVisibility(View.VISIBLE);

        // Tim thang cao diem
        int peakIndex = 0;
        double peakRevenue = -1d;
        for (int i = 0; i < dsThangGoc.size(); i++) {
            double dt = BaoCaoUtil.docSo(dsThangGoc.get(i), "tong_doanh_thu");
            if (dt > peakRevenue) {
                peakRevenue = dt;
                peakIndex = i;
            }
        }

        Map<String, Object> peakRow = dsThangGoc.get(peakIndex);
        String peakThang = BaoCaoUtil.docChuoi(peakRow, "thang", "--");
        int peakKhach = BaoCaoUtil.docSoNguyen(peakRow, "tong_so_khach");
        tvPeakMonthBadge.setText(
                "Cao điểm: " + BaoCaoUtil.dinhDangThangNgan(peakThang)
                        + " · " + BaoCaoUtil.dinhDangTienDayDu(Math.max(0d, peakRevenue))
                        + " (" + peakKhach + " khách)"
        );
        tvPeakMonthBadge.setVisibility(View.VISIBLE);

        List<BarEntry> entries = new ArrayList<>();
        List<String> labels = new ArrayList<>();
        List<Integer> colors = new ArrayList<>();

        for (int i = 0; i < dsThangGoc.size(); i++) {
            Map<String, Object> row = dsThangGoc.get(i);
            double dt = BaoCaoUtil.docSo(row, "tong_doanh_thu");
            float trieu = (float) (dt / 1_000_000d);

            entries.add(new BarEntry(i, trieu, row));
            labels.add(BaoCaoUtil.dinhDangThangNgan(BaoCaoUtil.docChuoi(row, "thang", "")));
            colors.add(i == peakIndex ? Color.parseColor("#0F5132") : Color.parseColor("#0D9488"));
        }

        BarDataSet dataSet = new BarDataSet(entries, "Doanh thu tháng");
        dataSet.setColors(colors);
        dataSet.setValueTextSize(10.5f);
        dataSet.setValueTextColor(Color.parseColor("#0F172A"));
        dataSet.setValueFormatter(new ValueFormatter() {
            @Override
            public String getBarLabel(BarEntry barEntry) {
                Object raw = barEntry.getData();
                if (raw instanceof Map) {
                    return BaoCaoUtil.dinhDangTienGon(BaoCaoUtil.docSo((Map<String, Object>) raw, "tong_doanh_thu"));
                }
                return BaoCaoUtil.dinhDangTrucTrieu(barEntry.getY());
            }
        });

        BarData barData = new BarData(dataSet);
        barData.setBarWidth(0.55f);
        barChartThang.setData(barData);

        XAxis xAxis = barChartThang.getXAxis();
        xAxis.setValueFormatter(new IndexAxisValueFormatter(labels));
        xAxis.setPosition(XAxis.XAxisPosition.BOTTOM);
        xAxis.setGranularity(1f);
        xAxis.setGranularityEnabled(true);
        xAxis.setLabelCount(Math.min(entries.size(), 6));
        xAxis.setDrawGridLines(false);
        xAxis.setAxisLineColor(Color.parseColor("#CBD5E1"));
        xAxis.setTextColor(Color.parseColor("#1E293B"));
        xAxis.setTextSize(11f);

        YAxis leftAxis = barChartThang.getAxisLeft();
        leftAxis.setAxisMinimum(0f);
        leftAxis.setSpaceTop(22f);
        leftAxis.setTextColor(Color.parseColor("#64748B"));
        leftAxis.setTextSize(10f);
        leftAxis.setGridColor(Color.parseColor("#E2E8F0"));
        leftAxis.enableGridDashedLine(8f, 6f, 0f);
        leftAxis.setDrawAxisLine(false);
        leftAxis.setValueFormatter(new ValueFormatter() {
            @Override
            public String getFormattedValue(float value) {
                return BaoCaoUtil.dinhDangTrucTrieu(value);
            }
        });

        barChartThang.getAxisRight().setEnabled(false);
        barChartThang.getLegend().setEnabled(false);
        barChartThang.getDescription().setEnabled(false);
        barChartThang.setFitBars(true);
        barChartThang.setDrawValueAboveBar(true);
        barChartThang.setDragXEnabled(true);
        barChartThang.setDragYEnabled(false);
        barChartThang.setScaleEnabled(false);
        barChartThang.setExtraBottomOffset(10f);
        ChartTooltipMarkerView markerThang = new ChartTooltipMarkerView(this, true);
        markerThang.setChartView(barChartThang);
        barChartThang.setMarker(markerThang);

        if (entries.size() > 6) {
            barChartThang.setVisibleXRangeMaximum(6f);
            barChartThang.moveViewToX(entries.size() - 6);
        }
        barChartThang.highlightValues(null);
        barChartThang.animateY(650);
        barChartThang.invalidate();
    }

    private void hienThiDanhSachTour() {
        layoutTourBreakdown.removeAllViews();
        List<Map<String, Object>> sorted = layDanhSachTourDaSapXep();
        tvBreakdownTitle.setText(uuTienLapDay
                ? "Xếp Hạng Theo Tỷ Lệ Lấp Đầy"
                : "Chi Tiết Doanh Thu Từng Tour");
        tvBreakdownCount.setText(sorted.size() + " tour");

        LayoutInflater inflater = LayoutInflater.from(this);
        DecimalFormat pctDf = new DecimalFormat("0.0");

        for (int i = 0; i < sorted.size(); i++) {
            Map<String, Object> row = sorted.get(i);
            View card = inflater.inflate(R.layout.item_bao_cao_tour, layoutTourBreakdown, false);

            TextView tvRank = card.findViewById(R.id.tvRankBadge);
            TextView tvTen = card.findViewById(R.id.tvTourTen);
            TextView tvSub = card.findViewById(R.id.tvTourSubInfo);
            TextView tvDt = card.findViewById(R.id.tvTourDoanhThu);
            TextView tvTyTrong = card.findViewById(R.id.tvTourTyTrong);
            ProgressBar pbLapDay = card.findViewById(R.id.progressLapDay);
            TextView tvLapDay = card.findViewById(R.id.tvTourLapDay);
            TextView tvTienHoan = card.findViewById(R.id.tvTourTienHoan);

            String tenTour = BaoCaoUtil.docChuoi(row, "ten_tour", "Tour #" + (i + 1));
            int tongSuat = BaoCaoUtil.docSoNguyen(row, "tong_suat");
            int tongCho = BaoCaoUtil.docSoNguyen(row, "tong_so_cho");
            int soKhach = BaoCaoUtil.docSoNguyen(row, "so_khach_da_dat");
            double doanhThu = BaoCaoUtil.docSo(row, "doanh_thu");
            double tienHoan = BaoCaoUtil.docSo(row, "tong_tien_hoan");
            double tyLeLapDay = BaoCaoUtil.docSo(row, "ty_le_lap_day_phan_tram");
            double tyTrong = BaoCaoUtil.tinhPhanTramDongGop(doanhThu, tongDoanhThuHeThong);

            tvRank.setText(String.valueOf(i + 1));
            tvRank.setBackgroundTintList(ColorStateList.valueOf(layMauTheoThuHang(i, doanhThu)));
            tvTen.setText(tenTour);
            tvSub.setText(tongSuat + " suất · " + soKhach + "/" + tongCho + " khách");
            tvDt.setText(BaoCaoUtil.dinhDangTienDayDu(doanhThu));
            tvTyTrong.setText(pctDf.format(tyTrong) + "% tổng DT");

            int pctInt = Math.max(0, Math.min(100, (int) Math.round(tyLeLapDay)));
            int mauLapDay = layMauLapDay(tyLeLapDay);
            pbLapDay.setProgress(pctInt);
            pbLapDay.setProgressTintList(ColorStateList.valueOf(mauLapDay));
            tvLapDay.setText("Lấp đầy " + pctDf.format(tyLeLapDay) + "%");
            tvLapDay.setTextColor(mauLapDay);

            if (tienHoan > 0) {
                tvTienHoan.setVisibility(View.VISIBLE);
                tvTienHoan.setText("Hoàn hủy: " + BaoCaoUtil.dinhDangTienDayDu(tienHoan));
            } else {
                tvTienHoan.setVisibility(View.GONE);
            }

            layoutTourBreakdown.addView(card);
        }
    }

    private int layMauTheoThuHang(int rankIndex, double doanhThu) {
        if (doanhThu <= 0d) return Color.parseColor("#94A3B8");
        if (rankIndex == 0) return Color.parseColor("#0F5132");
        if (rankIndex == 1) return Color.parseColor("#15803D");
        if (rankIndex == 2) return Color.parseColor("#0D9488");
        return Color.parseColor("#0284C7");
    }

    private int layMauLapDay(double tyLe) {
        if (tyLe >= 75d) return Color.parseColor("#15803D");
        if (tyLe >= 40d) return Color.parseColor("#0D9488");
        return Color.parseColor("#D97706");
    }

    private int dpToPx(int dp) {
        return Math.round(dp * getResources().getDisplayMetrics().density);
    }

    /** Tooltip hien thi day du ten tour/thang, doanh thu va thong so khi cham vao cot. */
    private static class ChartTooltipMarkerView extends MarkerView {
        private final boolean theoThang;
        private final TextView tvTitle;
        private final TextView tvValue;
        private final TextView tvMeta;

        ChartTooltipMarkerView(Context context, boolean theoThang) {
            super(context, R.layout.view_chart_marker);
            this.theoThang = theoThang;
            tvTitle = findViewById(R.id.tvMarkerTitle);
            tvValue = findViewById(R.id.tvMarkerValue);
            tvMeta = findViewById(R.id.tvMarkerMeta);
        }

        @Override
        public void refreshContent(Entry e, Highlight highlight) {
            if (e != null && e.getData() instanceof Map) {
                Map<String, Object> row = (Map<String, Object>) e.getData();
                if (theoThang) {
                    String thang = BaoCaoUtil.docChuoi(row, "thang", "--");
                    double dt = BaoCaoUtil.docSo(row, "tong_doanh_thu");
                    int khach = BaoCaoUtil.docSoNguyen(row, "tong_so_khach");
                    int suat = BaoCaoUtil.docSoNguyen(row, "so_suat_mo");
                    tvTitle.setText("Tháng " + thang);
                    tvValue.setText(BaoCaoUtil.dinhDangTienDayDu(dt));
                    tvMeta.setText(khach + " khách · " + suat + " suất mở");
                } else {
                    String tenTour = BaoCaoUtil.docChuoi(row, "ten_tour", "Tour");
                    double dt = BaoCaoUtil.docSo(row, "doanh_thu");
                    int khach = BaoCaoUtil.docSoNguyen(row, "so_khach_da_dat");
                    int cho = BaoCaoUtil.docSoNguyen(row, "tong_so_cho");
                    double lapDay = BaoCaoUtil.docSo(row, "ty_le_lap_day_phan_tram");
                    DecimalFormat df = new DecimalFormat("0.0");
                    tvTitle.setText(tenTour);
                    tvValue.setText(BaoCaoUtil.dinhDangTienDayDu(dt));
                    tvMeta.setText(khach + "/" + cho + " chỗ · Lấp đầy " + df.format(lapDay) + "%");
                }
            }
            super.refreshContent(e, highlight);
        }

        @Override
        public MPPointF getOffset() {
            return new MPPointF(-(getWidth() / 2f), -getHeight() - 12f);
        }
    }
}
