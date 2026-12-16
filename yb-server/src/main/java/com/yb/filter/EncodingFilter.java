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
 * 拦截范围 /api/**，在 WebConfig 里注册（见 filterRegistration 方法）。
 * <p>
 * 与登录拦截器（AuthInterceptor）的分工：
 * 过滤器在最外层，处理编码这类与业务无关的事；
 * 拦截器在 MVC 层，处理登录态判断这类与控制器相关的事。
 */
public class EncodingFilter implements Filter {

    private static final String UTF8 = "UTF-8";

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding(UTF8);
        response.setCharacterEncoding(UTF8);

        if (request instanceof HttpServletRequest req && response instanceof HttpServletResponse resp) {
            // 接口一律返回 JSON，防止浏览器按别的编码猜
            String uri = req.getRequestURI();
            if (uri != null && uri.startsWith("/api/")) {
                resp.setContentType("application/json;charset=UTF-8");
            }
            // 页面请求建会话，OnlineSessionListener 靠它统计在线人数
            // 页面已统一为 JSP，同时兼容 .html（避免以后加静态页时统计漏掉）；
            // uri 带 contextPath，根路径要按 contextPath 长度判断
            String ctx = req.getContextPath();
            boolean isPage = uri != null
                    && (uri.endsWith(".jsp") || uri.endsWith(".html") || uri.equals(ctx + "/") || uri.equals("/"));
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
