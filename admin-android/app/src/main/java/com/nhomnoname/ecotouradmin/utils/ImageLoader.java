package com.nhomnoname.ecotouradmin.utils;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.util.LruCache;
import android.widget.ImageView;
import com.nhomnoname.ecotouradmin.R;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;

/**
 * Bo tai anh nhe co LruCache bo nho cho danh sach Tour trong App Admin
 * (khong can them thu vien ngoai, tu dong tranh nham anh khi cuon RecyclerView).
 */
public final class ImageLoader {
    private static final String TAG = "NhomNoName_Log";
    private static final int MAX_THUMB_PX = 400;

    private static final LruCache<String, Bitmap> CACHE = new LruCache<String, Bitmap>(8 * 1024) {
        @Override
        protected int sizeOf(String key, Bitmap value) {
            return Math.max(1, value.getByteCount() / 1024);
        }
    };

    private static final ExecutorService EXECUTOR = Executors.newFixedThreadPool(4);
    private static final Handler MAIN = new Handler(Looper.getMainLooper());
    private static final OkHttpClient CLIENT = new OkHttpClient.Builder()
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(20, TimeUnit.SECONDS)
            .build();

    private ImageLoader() {}

    public static void luuCache(String url, Bitmap bmp) {
        if (url != null && !url.isEmpty() && bmp != null) {
            CACHE.put(url.trim(), bmp);
        }
    }

    public static void taiAnh(ImageView target, String rawUrl) {
        String url = rawUrl != null ? rawUrl.trim() : "";
        target.setTag(url);

        if (url.isEmpty() || (!url.startsWith("http://") && !url.startsWith("https://"))) {
            target.setScaleType(ImageView.ScaleType.CENTER_INSIDE);
            target.setImageResource(R.drawable.ic_tour);
            target.setColorFilter(Color.parseColor("#0F5132"));
            return;
        }

        Bitmap cached = CACHE.get(url);
        if (cached != null && !cached.isRecycled()) {
            target.clearColorFilter();
            target.setScaleType(ImageView.ScaleType.CENTER_CROP);
            target.setImageBitmap(cached);
            return;
        }

        target.setScaleType(ImageView.ScaleType.CENTER_INSIDE);
        target.setImageResource(R.drawable.ic_tour);
        target.setColorFilter(Color.parseColor("#0F5132"));

        EXECUTOR.execute(() -> {
            Bitmap decoded = taiVaNenTuMang(url);
            if (decoded != null) {
                CACHE.put(url, decoded);
            }
            MAIN.post(() -> {
                Object tag = target.getTag();
                if (!url.equals(tag)) return;
                if (decoded != null) {
                    target.clearColorFilter();
                    target.setScaleType(ImageView.ScaleType.CENTER_CROP);
                    target.setImageBitmap(decoded);
                } else {
                    target.setScaleType(ImageView.ScaleType.CENTER_INSIDE);
                    target.setImageResource(R.drawable.ic_tour);
                    target.setColorFilter(Color.parseColor("#0F5132"));
                }
            });
        });
    }

    private static Bitmap taiVaNenTuMang(String url) {
        try {
            Request req = new Request.Builder().url(url).build();
            try (Response res = CLIENT.newCall(req).execute()) {
                if (!res.isSuccessful() || res.body() == null) return null;
                byte[] bytes;
                try (InputStream is = res.body().byteStream();
                     ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
                    byte[] buf = new byte[8192];
                    int len;
                    while ((len = is.read(buf)) != -1) {
                        baos.write(buf, 0, len);
                    }
                    bytes = baos.toByteArray();
                }
                if (bytes.length == 0) return null;

                BitmapFactory.Options opts = new BitmapFactory.Options();
                opts.inJustDecodeBounds = true;
                BitmapFactory.decodeByteArray(bytes, 0, bytes.length, opts);

                int sample = 1;
                while (opts.outWidth / sample > MAX_THUMB_PX || opts.outHeight / sample > MAX_THUMB_PX) {
                    sample *= 2;
                }
                opts.inJustDecodeBounds = false;
                opts.inSampleSize = sample;
                return BitmapFactory.decodeByteArray(bytes, 0, bytes.length, opts);
            }
        } catch (Exception e) {
            Log.w(TAG, "Khong tai duoc anh thumbnail: " + url, e);
            return null;
        }
    }
}
