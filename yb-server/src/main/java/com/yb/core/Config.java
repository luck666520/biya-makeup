package com.yb.core;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

/**
 * 配置读取
 * <p>
 * 配置文件放在 classpath 根目录：yb.properties（开发用）、db.properties（数据库账号）。
 * 不再依赖 Spring 的 application.yml，容器启动时读一次，之后静态可取。
 */
public final class Config {

    private static final Properties PROPS = new Properties();
    private static boolean loaded = false;

    private Config() {
    }

    public static synchronized void load() {
        if (loaded) {
            return;
        }
        for (String name : new String[]{"yb.properties", "db.properties"}) {
            try (InputStream in = Config.class.getClassLoader().getResourceAsStream(name)) {
                if (in != null) {
                    PROPS.load(new InputStreamReader(in, StandardCharsets.UTF_8));
                }
            } catch (IOException e) {
                throw new IllegalStateException("读取配置失败：" + name, e);
            }
        }
        loaded = true;
    }

    public static String get(String key) {
        load();
        return PROPS.getProperty(key);
    }

    public static String get(String key, String defaultValue) {
        load();
        String v = PROPS.getProperty(key);
        return (v == null || v.isBlank()) ? defaultValue : v.trim();
    }

    public static int getInt(String key, int defaultValue) {
        String v = get(key);
        if (v == null || v.isBlank()) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    public static long getLong(String key, long defaultValue) {
        String v = get(key);
        if (v == null || v.isBlank()) {
            return defaultValue;
        }
        try {
            return Long.parseLong(v.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    /** token 签名密钥 */
    public static String tokenSecret() {
        return get("yb.token.secret", "yb-makeup-dev-secret-change-me");
    }

    /** token 有效期，默认 7 天 */
    public static long tokenTtl() {
        return getLong("yb.token.ttl", 7L * 24 * 3600 * 1000);
    }

    /** 上传目录 */
    public static String uploadDir() {
        return get("yb.upload.dir", "D:/yb/uploads");
    }
}
