package com.nhomnoname.ecotouradmin.api;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import android.util.Log;

import java.nio.charset.StandardCharsets;
import java.security.KeyStore;

import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/**
 * Luu tru phien dang nhap an toan:
 * - JWT token duoc ma hoa AES-256-GCM bang khoa trong AndroidKeyStore (khong luu ban ro).
 * - Vai tro / ho ten hien thi luu o SharedPreferences thong thuong.
 */
public class TokenStore {
    public static final String TAG = "NhomNoName_Log";
    private static final String PREF_NAME = "EcoTourAdminPrefs_NhomNoName";
    private static final String KEY_TOKEN_ENC = "token_enc";
    private static final String KEY_TOKEN_LEGACY = "token";
    private static final String KEYSTORE_PROVIDER = "AndroidKeyStore";
    private static final String KEY_ALIAS = "EcoTourAdminJwtKey_v1";
    private static final String TRANSFORMATION = "AES/GCM/NoPadding";
    private static final int GCM_IV_LENGTH = 12;
    private static final int GCM_TAG_BITS = 128;

    private static SecretKey layHoacTaoKhoa() throws Exception {
        KeyStore ks = KeyStore.getInstance(KEYSTORE_PROVIDER);
        ks.load(null);
        if (ks.containsAlias(KEY_ALIAS)) {
            KeyStore.Entry entry = ks.getEntry(KEY_ALIAS, null);
            if (entry instanceof KeyStore.SecretKeyEntry) {
                return ((KeyStore.SecretKeyEntry) entry).getSecretKey();
            }
        }
        KeyGenerator keyGen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE_PROVIDER);
        KeyGenParameterSpec spec = new KeyGenParameterSpec.Builder(
                KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT
        )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build();
        keyGen.init(spec);
        return keyGen.generateKey();
    }

    private static String maHoaToken(String plainToken) throws Exception {
        Cipher cipher = Cipher.getInstance(TRANSFORMATION);
        cipher.init(Cipher.ENCRYPT_MODE, layHoacTaoKhoa());
        byte[] iv = cipher.getIV();
        byte[] cipherBytes = cipher.doFinal(plainToken.getBytes(StandardCharsets.UTF_8));
        byte[] combined = new byte[iv.length + cipherBytes.length];
        System.arraycopy(iv, 0, combined, 0, iv.length);
        System.arraycopy(cipherBytes, 0, combined, iv.length, cipherBytes.length);
        return Base64.encodeToString(combined, Base64.NO_WRAP);
    }

    private static String giaiMaToken(String encoded) throws Exception {
        byte[] combined = Base64.decode(encoded, Base64.NO_WRAP);
        if (combined.length <= GCM_IV_LENGTH) {
            return "";
        }
        byte[] iv = new byte[GCM_IV_LENGTH];
        byte[] cipherBytes = new byte[combined.length - GCM_IV_LENGTH];
        System.arraycopy(combined, 0, iv, 0, GCM_IV_LENGTH);
        System.arraycopy(combined, GCM_IV_LENGTH, cipherBytes, 0, cipherBytes.length);
        Cipher cipher = Cipher.getInstance(TRANSFORMATION);
        cipher.init(Cipher.DECRYPT_MODE, layHoacTaoKhoa(), new GCMParameterSpec(GCM_TAG_BITS, iv));
        return new String(cipher.doFinal(cipherBytes), StandardCharsets.UTF_8);
    }

    public static void luuPhien(Context ctx, String token, String vaiTro, String hoTen) {
        SharedPreferences prefs = ctx.getApplicationContext()
                .getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit()
                .remove(KEY_TOKEN_LEGACY)
                .putString("vai_tro", vaiTro)
                .putString("ho_ten", hoTen);
        if (token != null && !token.isEmpty()) {
            try {
                editor.putString(KEY_TOKEN_ENC, maHoaToken(token));
            } catch (Exception e) {
                Log.e(TAG, "Khong the ma hoa JWT bang AndroidKeyStore", e);
                editor.remove(KEY_TOKEN_ENC);
            }
        } else {
            editor.remove(KEY_TOKEN_ENC);
        }
        editor.apply();
    }

    public static String layToken(Context ctx) {
        SharedPreferences prefs = ctx.getApplicationContext()
                .getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE);
        String enc = prefs.getString(KEY_TOKEN_ENC, "");
        if (enc != null && !enc.isEmpty()) {
            try {
                return giaiMaToken(enc);
            } catch (Exception e) {
                Log.w(TAG, "Giai ma JWT that bai, xoa phien cu", e);
                prefs.edit().remove(KEY_TOKEN_ENC).apply();
                return "";
            }
        }
        // Di chuyen tu dong token ban ro cu (neu cai de tu ban v1.1 len v1.2) sang ma hoa Keystore
        String legacy = prefs.getString(KEY_TOKEN_LEGACY, "");
        if (legacy != null && !legacy.isEmpty()) {
            try {
                prefs.edit()
                        .putString(KEY_TOKEN_ENC, maHoaToken(legacy))
                        .remove(KEY_TOKEN_LEGACY)
                        .apply();
                return legacy;
            } catch (Exception e) {
                Log.w(TAG, "Khong di chuyen duoc token cu sang Keystore", e);
                prefs.edit().remove(KEY_TOKEN_LEGACY).apply();
            }
        }
        return "";
    }

    public static String layVaiTro(Context ctx) {
        return ctx.getApplicationContext()
                .getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
                .getString("vai_tro", "");
    }

    public static String layHoTen(Context ctx) {
        return ctx.getApplicationContext()
                .getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
                .getString("ho_ten", "");
    }

    public static void xoaPhien(Context ctx) {
        ctx.getApplicationContext()
                .getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
                .edit()
                .clear()
                .apply();
    }
}
