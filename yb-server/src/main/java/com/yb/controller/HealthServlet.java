package com.yb.controller;

import com.yb.common.R;
import com.yb.core.BaseServlet;
import com.yb.listener.OnlineSessionListener;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 连通性检查，只用来确认服务起来了：GET /api/health
 */
@WebServlet("/api/health")
public class HealthServlet extends BaseServlet {

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        execute(resp, () -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("service", "yb-server");
            m.put("time", LocalDateTime.now().toString());
            // 由 OnlineSessionListener 维护，会话建立/销毁时增减
            m.put("onlineSessions", OnlineSessionListener.getOnlineCount());
            return m;
        });
    }
}
