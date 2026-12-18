package com.nhomnoname.ecotouradmin.ui.datcho;

import android.graphics.Color;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.models.DatChoItem;
import java.text.DecimalFormat;
import java.util.List;

public class DatChoAdapter extends RecyclerView.Adapter<DatChoAdapter.DatChoViewHolder> {
    public static final String TAG = "NhomNoName_Log";

    public interface OnHuyClickListener {
        void onHuyClick(DatChoItem item);
    }

    private final List<DatChoItem> danhSach;
    private final OnHuyClickListener listener;
    private final boolean choPhepQuanTriHuy;
    private final DecimalFormat formatter = new DecimalFormat("#,###");

    public DatChoAdapter(List<DatChoItem> danhSach, boolean choPhepQuanTriHuy, OnHuyClickListener listener) {
        this.danhSach = danhSach;
        this.choPhepQuanTriHuy = choPhepQuanTriHuy;
        this.listener = listener;
    }

    @NonNull
    @Override
    public DatChoViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View v = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_dat_cho, parent, false);
        return new DatChoViewHolder(v);
    }

    @Override
    public void onBindViewHolder(@NonNull DatChoViewHolder holder, int position) {
        DatChoItem item = danhSach.get(position);
        String tenTour = item.tenTour != null ? item.tenTour : ("Suất #" + item.suatId);

        holder.tvMaVeBadge.setText("Mã vé: " + item.maVe);
        holder.tvMaVeVaTour.setText(tenTour);
        holder.tvThongTinKhach.setText("Khách: " + (item.hoTenKhach != null ? item.hoTenKhach : ("ID " + item.khachId))
                + " • " + item.soNguoiLon + " NL, " + item.soTreEm + " TE");

        String tongStr = formatter.format(item.tongTien) + " đ";
        String kmInfo = item.tienGiam > 0
                ? " (KM " + (item.maKhuyenMai != null ? item.maKhuyenMai : "") + ": -" + formatter.format(item.tienGiam) + " đ)"
                : "";
        if (item.tienHoan > 0) {
            holder.tvTongTienTrangThai.setText("Tổng: " + tongStr + kmInfo + " • Hoàn: " + formatter.format(item.tienHoan) + " đ");
        } else {
            holder.tvTongTienTrangThai.setText("Tổng thanh toán: " + tongStr + kmInfo);
        }

        boolean suatDaKetThuc = "KHOI_HANH".equals(item.trangThaiSuat)
                || "HOAN_TAT".equals(item.trangThaiSuat)
                || "DA_HOAN_TAT".equals(item.trangThaiSuat)
                || "DA_HUY".equals(item.trangThaiSuat);

        String nhom = xacDinhNhomTrangThai(item);
        if ("DA_HUY".equals(nhom)) {
            holder.tvDatChoTrangThai.setText("ĐÃ HỦY");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#B91C1C"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#FEE2E2"));
        } else if ("HOAN_TAT".equals(nhom)) {
            holder.tvDatChoTrangThai.setText("HOÀN TẤT");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#0F766E"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#CCFBF1"));
        } else if ("DA_CHECKIN".equals(nhom)) {
            holder.tvDatChoTrangThai.setText("ĐÃ CHECK-IN");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#1D4ED8"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#DBEAFE"));
        } else if ("KHOI_HANH".equals(item.trangThaiSuat)) {
            holder.tvDatChoTrangThai.setText("ĐANG KHỞI HÀNH");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#B45309"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#FEF3C7"));
        } else if ("DA_DAT".equals(item.trangThai)) {
            holder.tvDatChoTrangThai.setText("ĐÃ ĐẶT");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#15803D"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#DCFCE7"));
        } else {
            holder.tvDatChoTrangThai.setText("ĐÃ XÁC NHẬN");
            holder.tvDatChoTrangThai.setTextColor(Color.parseColor("#15803D"));
            holder.tvDatChoTrangThai.setBackgroundColor(Color.parseColor("#DCFCE7"));
        }

        boolean choPhepHuy = choPhepQuanTriHuy
                && ("DA_XAC_NHAN".equals(item.trangThai) || "DA_DAT".equals(item.trangThai))
                && !suatDaKetThuc;
        if (choPhepHuy) {
            holder.btnHuyDon.setVisibility(View.VISIBLE);
            holder.btnHuyDon.setOnClickListener(v -> listener.onHuyClick(item));
        } else {
            holder.btnHuyDon.setVisibility(View.GONE);
        }
    }

    /**
     * Chuẩn hóa nhóm trạng thái đồng bộ với Client Flutter:
     * DA_HUY -> HOAN_TAT (chỉ khi đơn hoàn tất hoặc đã check-in & suất hoàn tất) -> DA_CHECKIN -> CHO_DI.
     */
    public static String xacDinhNhomTrangThai(DatChoItem item) {
        if (item == null) return "CHO_DI";
        if ("DA_HUY".equals(item.trangThai) || "DA_HUY".equals(item.trangThaiSuat)) {
            return "DA_HUY";
        }
        boolean suatHoanTat = "HOAN_TAT".equals(item.trangThaiSuat) || "DA_HOAN_TAT".equals(item.trangThaiSuat);
        if ("HOAN_TAT".equals(item.trangThai)
                || "DA_HOAN_TAT".equals(item.trangThai)
                || ("DA_CHECKIN".equals(item.trangThai) && suatHoanTat)) {
            return "HOAN_TAT";
        }
        if ("DA_CHECKIN".equals(item.trangThai)) {
            return "DA_CHECKIN";
        }
        return "CHO_DI";
    }

    @Override
    public int getItemCount() {
        return danhSach.size();
    }

    static class DatChoViewHolder extends RecyclerView.ViewHolder {
        TextView tvMaVeBadge, tvDatChoTrangThai, tvMaVeVaTour, tvThongTinKhach, tvTongTienTrangThai;
        Button btnHuyDon;

        public DatChoViewHolder(@NonNull View itemView) {
            super(itemView);
            tvMaVeBadge = itemView.findViewById(R.id.tvMaVeBadge);
            tvDatChoTrangThai = itemView.findViewById(R.id.tvDatChoTrangThai);
            tvMaVeVaTour = itemView.findViewById(R.id.tvMaVeVaTour);
            tvThongTinKhach = itemView.findViewById(R.id.tvThongTinKhach);
            tvTongTienTrangThai = itemView.findViewById(R.id.tvTongTienTrangThai);
            btnHuyDon = itemView.findViewById(R.id.btnHuyDon);
        }
    }
}
