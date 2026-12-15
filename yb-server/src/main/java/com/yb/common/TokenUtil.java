package com.yb.common;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

/**
 * 极简 token：base64url(payload) + "." + base64url(HMAC-SHA256)
 * payload 里放 userId:role:过期时间戳，签名用配置里的 secret。
 * 不引第三方 JWT 库，JDK 自带算法就够用，也省得依赖下不下来。
 */
public final class TokenUtil {

    private TokenUtil() {
    }

    public static String create(long userId, int role, long ttlMillis, String secret) {
        long expireAt = System.currentTimeMillis() + ttlMillis;
        String payload = userId + ":" + role + ":" + expireAt;
        String body = b64(payload.getBytes(StandardCharsets.UTF_8));
        return body + "." + b64(sign(body, secret));
    }

    /**
     * 校验并解析 token
     *
     * @return long[]{userId, role, expireAt}，无效或过期返回 null
     */
    public static long[] parse(String token, String secret) {
        if (token == null || token.isBlank()) {
            return null;
        }
        int dot = token.indexOf('.');
        if (dot <= 0 || dot == token.length() - 1) {
            return null;
        }
        String body = token.substring(0, dot);
        String sig = token.substring(dot + 1);
        if (!constantEquals(sig, b64(sign(body, secret)))) {
            return null;
        }
        try {
            String payload = new String(Base64.getUrlDecoder().decode(body), StandardCharsets.UTF_8);
            String[] parts = payload.split(":");
            if (parts.length != 3) {
                return null;
            }
            long userId = Long.parseLong(parts[0]);
            int role = Integer.parseInt(parts[1]);
            long expireAt = Long.parseLong(parts[2]);
            if (expireAt < System.currentTimeMillis()) {
                return null;
            }
            return new long[]{userId, role, expireAt};
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private static byte[] sign(String body, String secret) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            return mac.doFinal(body.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            throw new IllegalStateException("token 签名失败", e);
        }
    }

    private static String b64(byte[] bytes) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private static boolean constantEquals(String a, String b) {
        if (a == null || b == null || a.length() != b.length()) {
            return false;
        }
        int result = 0;
        for (int i = 0; i < a.length(); i++) {
            result |= a.charAt(i) ^ b.charAt(i);
        }
        return result == 0;
    }
}
