package com.yb.core;

import com.yb.common.BizException;
import com.yb.common.R;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 接口 Servlet 基类
 * <p>
 * 把原来 Spring MVC 里由框架完成的事自己写一遍：
 * 1. 读请求体 JSON、填进实体（替代 @RequestBody）
 * 2. 统一包装返回 R 并写回 JSON（替代 @RestController + 消息转换器）
 * 3. 统一异常处理：BizException 转 code=1，其它异常转 code=500（替代@ControllerAdvice）
 * 4. 从路径里取 id 等参数（替代 @PathVariable）
 */
public abstract class BaseServlet extends HttpServlet {

    /** 业务动作，返回值会被包装成 R.ok(data) */
    @FunctionalInterface
    protected interface Action {
        Object call() throws Exception;
    }

    /** 执行一个业务动作并输出 JSON */
    protected void execute(HttpServletResponse resp, Action action) throws IOException {
        try {
            Object data = action.call();
            writeJson(resp, 200, R.ok(data));
        } catch (BizException e) {
            writeJson(resp, 200, R.fail(e.getMessage()));
        } catch (IllegalArgumentException e) {
            writeJson(resp, 200, R.fail(e.getMessage() == null ? "参数格式不对" : e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace();
            writeJson(resp, 200, R.fail(500, "服务器开小差了：" + e.getMessage()));
        }
    }

    protected void writeJson(HttpServletResponse resp, int status, Object body) throws IOException {
        resp.setStatus(status);
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        resp.getWriter().write(Json.write(body));
    }

    /** 读请求体原始文本 */
    protected String body(HttpServletRequest req) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            char[] buf = new char[2048];
            int n;
            while ((n = reader.read(buf)) != -1) {
                sb.append(buf, 0, n);
            }
        }
        return sb.toString();
    }

    /** 请求体 → 实体 */
    protected <T> T bean(HttpServletRequest req, Class<T> type) throws IOException {
        Map<String, Object> map = Json.parseObject(body(req));
        return Json.toBean(map, type);
    }

    /** 去掉 contextPath 后的路径段，如 /api/clothes/3/online → [api, clothes, 3, online] */
    protected List<String> segments(HttpServletRequest req) {
        String uri = req.getRequestURI();
        String ctx = req.getContextPath();
        if (ctx != null && !ctx.isEmpty() && uri.startsWith(ctx)) {
            uri = uri.substring(ctx.length());
        }
        List<String> list = new ArrayList<>();
        for (String s : uri.split("/")) {
            if (!s.isBlank()) {
                list.add(s);
            }
        }
        return list;
    }

    /** 取第 idx 段并转 Long，取不到返回 null */
    protected Long segmentLong(HttpServletRequest req, int idx) {
        List<String> seg = segments(req);
        if (idx >= seg.size()) {
            return null;
        }
        try {
            return Long.parseLong(seg.get(idx));
        } catch (NumberFormatException e) {
            return null;
        }
    }

    protected Long paramLong(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        if (v == null || v.isBlank()) {
            return null;
        }
        try {
            return Long.parseLong(v.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    protected Integer paramInt(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        if (v == null || v.isBlank()) {
            return null;
        }
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** 请求方法是 PATCH 之类的场景用不到，这里统一按 GET/POST/PUT/DELETE 分发 */
    protected boolean is(String method, HttpServletRequest req) {
        return method.equalsIgnoreCase(req.getMethod());
    }
}
