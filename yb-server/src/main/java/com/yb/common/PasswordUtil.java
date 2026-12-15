package com.yb.common;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 密码存储：PBKDF2WithHmacSHA256 + 随机盐
 * 存进库里的格式：pbkdf2$迭代次数$盐$哈希值
 */
public final class PasswordUtil {

    private static final String ALGO = "PBKDF2WithHmacSHA256";
    private static final int ITERATIONS = 12000;
    private static final int KEY_LENGTH = 32;
    private static final int SALT_LENGTH = 16;

    private PasswordUtil() {
    }

    public static String hash(String raw) {
        byte[] salt = new byte[SALT_LENGTH];
        new SecureRandom().nextBytes(salt);
        byte[] dk = pbkdf2(raw, salt, ITERATIONS, KEY_LENGTH);
        return "pbkdf2$" + ITERATIONS + "$" + enc(salt) + "$" + enc(dk);
    }

    public static boolean verify(String raw, String stored) {
        if (raw == null || stored == null || stored.isBlank()) {
            return false;
        }
        String[] parts = stored.split("\\$");
        if (parts.length != 4 || !"pbkdf2".equals(parts[0])) {
            return false;
        }
        try {
            int iterations = Integer.parseInt(parts[1]);
            byte[] salt = Base64.getDecoder().decode(parts[2]);
            byte[] expect = Base64.getDecoder().decode(parts[3]);
            byte[] actual = pbkdf2(raw, salt, iterations, expect.length);
            return MessageDigest.isEqual(expect, actual);
        } catch (RuntimeException e) {
            return false;
        }
    }

    private static byte[] pbkdf2(String raw, byte[] salt, int iterations, int keyLength) {
        PBEKeySpec spec = new PBEKeySpec(raw.toCharArray(), salt, iterations, keyLength * 8);
        try {
            return SecretKeyFactory.getInstance(ALGO).generateSecret(spec).getEncoded();
        } catch (Exception e) {
            throw new IllegalStateException("密码加密失败", e);
        } finally {
            spec.clearPassword();
        }
    }

    private static String enc(byte[] bytes) {
        return Base64.getEncoder().encodeToString(bytes);
    }
}
