package com.yb.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * 统一编码过滤器
 * <p>
 * 所有请求强制按 UTF-8 解析参数、按 UTF-8 输出响应，避免中文参数乱码。
 * 拦截范围 /*，在 web.xml 里注册。
 * <p>
 * 与登录过滤器（AuthFilter）的分工：
 * 编码过滤器在最外层，处理编码这类与业务无关的事；
 * 登录过滤器只拦 /api/**，处理登录态判断这类与接口相关的事。
 */
public class EncodingFilter implements Filter {

    private static final String UTF8 = "UTF-8";

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding(UTF8);
        response.setCharacterEncoding(UTF8);

        if (request instanceof HttpServletRequest req && response instanceof HttpServletResponse resp) {
            String uri = req.getRequestURI();
            String ctx = req.getContextPath();
            String path = uri == null ? "" : uri;
            if (ctx != null && !ctx.isEmpty() && path.startsWith(ctx)) {
                path = path.substring(ctx.length());
            }
            // 接口一律返回 JSON，防止浏览器按别的编码猜
            if (path.startsWith("/api/")) {
                resp.setContentType("application/json;charset=UTF-8");
            }
            // 页面请求建会话，OnlineSessionListener 靠它统计在线人数
            boolean isPage = path.endsWith(".jsp") || path.endsWith(".html") || path.equals("/") || path.isEmpty();
            if (isPage) {
                req.getSession(true);
            }
        }

        long start = System.currentTimeMillis();
        try {
            chain.doFilter(request, response);
        } finally {
            // 慢接口打一行日志，方便排查下单、上传这类耗时操作
            long cost = System.currentTimeMillis() - start;
            if (cost > 1000 && request instanceof HttpServletRequest req2) {
                System.out.println("[慢请求] " + req2.getMethod() + " " + req2.getRequestURI() + " 用时 " + cost + " ms");
            }
        }
    }
}
