package com.nhomnoname.ecotouradmin.ui.khuyenmai;

import android.graphics.Color;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import com.nhomnoname.ecotouradmin.R;
import com.nhomnoname.ecotouradmin.models.KhuyenMai;
import java.text.DecimalFormat;
import java.util.List;

public class KhuyenMaiAdapter extends RecyclerView.Adapter<KhuyenMaiAdapter.KmViewHolder> {
    public static final String TAG = "NhomNoName_Log";

    public interface OnKhuyenMaiActionListener {
        void onToggleTrangThai(KhuyenMai km);
        void onEditKm(KhuyenMai km);
        void onDeleteKm(KhuyenMai km);
    }

    private final List<KhuyenMai> danhSach;
    private final OnKhuyenMaiActionListener listener;
    private final DecimalFormat fmt = new DecimalFormat("#,###");

    public KhuyenMaiAdapter(List<KhuyenMai> danhSach, OnKhuyenMaiActionListener listener) {
        this.danhSach = danhSach;
        this.listener = listener;
    }

    @NonNull
    @Override
    public KmViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View v = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_khuyen_mai, parent, false);
        return new KmViewHolder(v);
    }

    @Override
    public void onBindViewHolder(@NonNull KmViewHolder h, int position) {
        KhuyenMai km = danhSach.get(position);
        h.tvKmMa.setText(km.ma != null ? km.ma : "");
        h.tvKmTieuDe.setText(km.tieuDe != null ? km.tieuDe : "");
        if (km.moTa != null && !km.moTa.trim().isEmpty()) {
            h.tvKmMoTa.setVisibility(View.VISIBLE);
            h.tvKmMoTa.setText(km.moTa);
        } else {
            h.tvKmMoTa.setVisibility(View.GONE);
        }

        boolean dangHoatDong = "HOAT_DONG".equalsIgnoreCase(km.trangThai);
        if (dangHoatDong) {
            h.tvKmTrangThai.setText("HOẠT ĐỘNG");
            h.tvKmTrangThai.setTextColor(Color.parseColor("#15803D"));
            h.tvKmTrangThai.setBackgroundColor(Color.parseColor("#DCFCE7"));
            h.btnToggleKm.setText("Tạm dừng");
            h.btnToggleKm.setTextColor(Color.parseColor("#D97706"));
        } else {
            h.tvKmTrangThai.setText("TẠM DỪNG");
            h.tvKmTrangThai.setTextColor(Color.parseColor("#B91C1C"));
            h.tvKmTrangThai.setBackgroundColor(Color.parseColor("#FEE2E2"));
            h.btnToggleKm.setText("Kích hoạt");
            h.btnToggleKm.setTextColor(Color.parseColor("#15803D"));
        }

        String mucGiam;
        if ("PHAN_TRAM".equalsIgnoreCase(km.loaiGiam)) {
            mucGiam = "Giảm " + Math.round(km.giaTri) + "%"
                    + (km.giamToiDa != null && km.giamToiDa > 0
                    ? " (Tối đa " + fmt.format(Math.round(km.giamToiDa)) + "đ)"
                    : "");
        } else {
            mucGiam = "Giảm " + fmt.format(Math.round(km.giaTri)) + "đ";
        }

        String dkDon = km.donToiThieu > 0 ? "Đơn từ " + fmt.format(Math.round(km.donToiThieu)) + "đ" : "Mọi đơn";
        String dkKhach = Math.max(1, km.soKhachToiThieu) > 1 ? ("Từ " + km.soKhachToiThieu + " khách") : "Từ 1 khách";
        h.tvKmDieuKien.setText(mucGiam + " • " + dkDon + " • " + dkKhach);

        String luotStr = km.gioiHanLuot != null && km.gioiHanLuot > 0
                ? "Đã dùng: " + km.daSuDung + " / " + km.gioiHanLuot + " lượt"
                : "Đã dùng: " + km.daSuDung + " lượt (Không giới hạn)";
        h.tvKmLuotDung.setText(luotStr);

        h.btnToggleKm.setOnClickListener(v -> {
            if (listener != null) listener.onToggleTrangThai(km);
        });
        h.btnEditKm.setOnClickListener(v -> {
            if (listener != null) listener.onEditKm(km);
        });
        h.btnDeleteKm.setOnClickListener(v -> {
            if (listener != null) listener.onDeleteKm(km);
        });
    }

    @Override
    public int getItemCount() {
        return danhSach.size();
    }

    static class KmViewHolder extends RecyclerView.ViewHolder {
        TextView tvKmMa, tvKmTrangThai, tvKmTieuDe, tvKmMoTa, tvKmDieuKien, tvKmLuotDung;
        Button btnToggleKm, btnEditKm, btnDeleteKm;

        KmViewHolder(@NonNull View itemView) {
            super(itemView);
            tvKmMa = itemView.findViewById(R.id.tvKmMa);
            tvKmTrangThai = itemView.findViewById(R.id.tvKmTrangThai);
            tvKmTieuDe = itemView.findViewById(R.id.tvKmTieuDe);
            tvKmMoTa = itemView.findViewById(R.id.tvKmMoTa);
            tvKmDieuKien = itemView.findViewById(R.id.tvKmDieuKien);
            tvKmLuotDung = itemView.findViewById(R.id.tvKmLuotDung);
            btnToggleKm = itemView.findViewById(R.id.btnToggleKm);
            btnEditKm = itemView.findViewById(R.id.btnEditKm);
            btnDeleteKm = itemView.findViewById(R.id.btnDeleteKm);
        }
    }
}
