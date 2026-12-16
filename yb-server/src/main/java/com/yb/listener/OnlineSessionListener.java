package com.yb.listener;

import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;

import java.util.concurrent.atomic.AtomicInteger;

/**
 * 在线人数监听器
 * <p>
 * 会话创建时 +1、销毁时 -1，维护当前在线会话数。
 * 目前前台用 token 而非 Session 保持登录，这个数字表示"最近有人打开过页面"的会话量，
 * 用在健康检查接口 /api/health 里，也方便答辩时演示监听器的作用。
 */
public class OnlineSessionListener implements HttpSessionListener {

    private static final AtomicInteger ONLINE = new AtomicInteger(0);

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        ONLINE.incrementAndGet();
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        ONLINE.decrementAndGet();
    }

    /** 当前在线会话数 */
    public static int getOnlineCount() {
        return ONLINE.get();
    }
}
