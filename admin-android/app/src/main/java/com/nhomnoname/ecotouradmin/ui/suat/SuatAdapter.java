package com.nhomnoname.ecotouradmin.ui.suat;

import android.graphics.Color;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.models.SuatKhoiHanh;
import java.util.List;

public class SuatAdapter extends RecyclerView.Adapter<SuatAdapter.SuatViewHolder> {
    public static final String TAG = "NhomNoName_Log";

    public interface OnSuatActionListener {
        void onEditSuat(SuatKhoiHanh suat);
        void onChangeStatusSuat(SuatKhoiHanh suat);
        void onDeleteSuat(SuatKhoiHanh suat);
    }

    private final List<SuatKhoiHanh> danhSachSuat;
    private final OnSuatActionListener listener;

    public SuatAdapter(List<SuatKhoiHanh> danhSachSuat, OnSuatActionListener listener) {
        this.danhSachSuat = danhSachSuat;
        this.listener = listener;
    }

    @NonNull
    @Override
    public SuatViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_suat, parent, false);
        return new SuatViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull SuatViewHolder holder, int position) {
        SuatKhoiHanh suat = danhSachSuat.get(position);

        String ngayDep = dinhDangNgay(suat.ngayDi);
        holder.tvSuatNgayDi.setText("Ngày: " + ngayDep + " • " + (suat.gioTapTrung != null ? suat.gioTapTrung : ""));

        // Trạng thái suất
        if ("MO_BAN".equalsIgnoreCase(suat.trangThai) || "NHAN_KHACH".equalsIgnoreCase(suat.trangThai)) {
            if (suat.soChoConLai <= 0) {
                holder.tvSuatTrangThai.setText("HẾT CHỖ");
                holder.tvSuatTrangThai.setTextColor(Color.parseColor("#B45309"));
                holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#FEF3C7"));
            } else {
                holder.tvSuatTrangThai.setText("MỞ BÁN");
                holder.tvSuatTrangThai.setTextColor(Color.parseColor("#15803D"));
                holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#DCFCE7"));
            }
        } else if ("HET_CHO".equalsIgnoreCase(suat.trangThai)) {
            holder.tvSuatTrangThai.setText("HẾT CHỖ");
            holder.tvSuatTrangThai.setTextColor(Color.parseColor("#B45309"));
            holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#FEF3C7"));
        } else if ("KHOI_HANH".equalsIgnoreCase(suat.trangThai)) {
            holder.tvSuatTrangThai.setText("KHỞI HÀNH");
            holder.tvSuatTrangThai.setTextColor(Color.parseColor("#1D4ED8"));
            holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#DBEAFE"));
        } else if ("HOAN_TAT".equalsIgnoreCase(suat.trangThai)) {
            holder.tvSuatTrangThai.setText("HOÀN TẤT");
            holder.tvSuatTrangThai.setTextColor(Color.parseColor("#0F766E"));
            holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#CCFBF1"));
        } else {
            holder.tvSuatTrangThai.setText("ĐÃ HỦY");
            holder.tvSuatTrangThai.setTextColor(Color.parseColor("#B91C1C"));
            holder.tvSuatTrangThai.setBackgroundColor(Color.parseColor("#FEE2E2"));
        }

        holder.tvSuatDiemTapTrung.setText("Điểm đón: " + (suat.diemTapTrung != null ? suat.diemTapTrung : ""));
        holder.tvSuatPhuongTien.setText("Phương tiện: " + (suat.phuongTien != null ? suat.phuongTien : ""));

        if (suat.tenHdv != null && !suat.tenHdv.isEmpty()) {
            String sdt = suat.sdtHdv != null ? " (" + suat.sdtHdv + ")" : "";
            holder.tvSuatHdv.setText("HDV: " + suat.tenHdv + sdt);
        } else {
            holder.tvSuatHdv.setText("HDV: Chưa chỉ định");
        }

        int phanTram = suat.soCho > 0 ? Math.min(100, (suat.soChoDaDat * 100) / suat.soCho) : 0;
        holder.progressSuatCapacity.setProgress(phanTram);

        if (suat.soChoConLai > 0) {
            holder.tvSuatChoTrong.setText("Còn trống: " + suat.soChoConLai + " / " + suat.soCho + " chỗ (Đã đặt " + suat.soChoDaDat + ")");
            holder.tvSuatChoTrong.setTextColor(Color.parseColor("#0F5132"));
        } else {
            holder.tvSuatChoTrong.setText("Đã kín chỗ: " + suat.soChoDaDat + " / " + suat.soCho + " khách");
            holder.tvSuatChoTrong.setTextColor(Color.parseColor("#DC2626"));
        }

        holder.btnEditSuat.setOnClickListener(v -> {
            if (listener != null) listener.onEditSuat(suat);
        });
        holder.btnChangeStatusSuat.setOnClickListener(v -> {
            if (listener != null) listener.onChangeStatusSuat(suat);
        });
        holder.btnDeleteSuat.setOnClickListener(v -> {
            if (listener != null) listener.onDeleteSuat(suat);
        });
    }

    private String dinhDangNgay(String raw) {
        if (raw == null || raw.isEmpty()) return "";
        String datePart = raw.length() >= 10 ? raw.substring(0, 10) : raw;
        String[] parts = datePart.split("-");
        if (parts.length == 3) {
            return parts[2] + "/" + parts[1] + "/" + parts[0];
        }
        return raw;
    }

    @Override
    public int getItemCount() {
        return danhSachSuat.size();
    }

    public static class SuatViewHolder extends RecyclerView.ViewHolder {
        TextView tvSuatNgayDi, tvSuatTrangThai, tvSuatDiemTapTrung, tvSuatPhuongTien, tvSuatHdv, tvSuatChoTrong;
        ProgressBar progressSuatCapacity;
        Button btnEditSuat, btnChangeStatusSuat, btnDeleteSuat;

        public SuatViewHolder(@NonNull View itemView) {
            super(itemView);
            tvSuatNgayDi = itemView.findViewById(R.id.tvSuatNgayDi);
            tvSuatTrangThai = itemView.findViewById(R.id.tvSuatTrangThai);
            tvSuatDiemTapTrung = itemView.findViewById(R.id.tvSuatDiemTapTrung);
            tvSuatPhuongTien = itemView.findViewById(R.id.tvSuatPhuongTien);
            tvSuatHdv = itemView.findViewById(R.id.tvSuatHdv);
            tvSuatChoTrong = itemView.findViewById(R.id.tvSuatChoTrong);
            progressSuatCapacity = itemView.findViewById(R.id.progressSuatCapacity);
            btnEditSuat = itemView.findViewById(R.id.btnEditSuat);
            btnChangeStatusSuat = itemView.findViewById(R.id.btnChangeStatusSuat);
            btnDeleteSuat = itemView.findViewById(R.id.btnDeleteSuat);
        }
    }
}
