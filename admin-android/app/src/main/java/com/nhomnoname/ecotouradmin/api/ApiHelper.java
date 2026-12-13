package com.nhomnoname.ecotouradmin.api;

import android.app.Activity;
import android.content.Intent;
import android.widget.Toast;
import com.google.gson.Gson;
import com.nhomnoname.ecotouradmin.ui.auth.LoginActivity;
import java.util.Map;
import retrofit2.Response;

public final class ApiHelper {
    private ApiHelper() {}

    public static String parseLoi(Response<?> res, String macDinh) {
        try {
            if (res != null && res.errorBody() != null) {
                String raw = res.errorBody().string();
                Map<?, ?> map = new Gson().fromJson(raw, Map.class);
                if (map != null) {
                    if (map.get("loi") != null && !String.valueOf(map.get("loi")).trim().isEmpty()) {
                        return String.valueOf(map.get("loi"));
                    }
                    if (map.get("thongBao") != null && !String.valueOf(map.get("thongBao")).trim().isEmpty()) {
                        return String.valueOf(map.get("thongBao"));
                    }
                }
            }
        } catch (Exception ignored) {}
        int code = res != null ? res.code() : 0;
        return macDinh + (code > 0 ? " (Mã: " + code + ")" : "");
    }

    public static boolean xuLyNeuHetPhien(Activity activity, Response<?> res) {
        if (res != null && res.code() == 401) {
            TokenStore.xoaPhien(activity);
            Toast.makeText(activity, "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại", Toast.LENGTH_LONG).show();
            Intent intent = new Intent(activity, LoginActivity.class);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
            activity.startActivity(intent);
            activity.finish();
            return true;
        }
        return false;
    }
}
