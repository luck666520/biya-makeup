package com.yb.controller;

import com.yb.common.R;
import com.yb.listener.OnlineSessionListener;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

/**
 * 连通性检查，只用来确认服务起来了
 */
@RestController
@RequestMapping("/api/health")
public class HealthController {

    @GetMapping
    public R<Map<String, Object>> health() {
        Map<String, Object> m = new HashMap<>();
        m.put("service", "yb-server");
        m.put("time", LocalDateTime.now().toString());
        // 由 OnlineSessionListener 维护，会话建立/销毁时增减
        m.put("onlineSessions", OnlineSessionListener.getOnlineCount());
        return R.ok(m);
    }
}
