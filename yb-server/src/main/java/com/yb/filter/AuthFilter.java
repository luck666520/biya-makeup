package com.yb.filter;

import com.yb.common.UserContext;
import com.yb.core.Config;
import com.yb.util.TokenUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

/**
 * 登录校验过滤器（替代原来的 Spring HandlerInterceptor）
 * <p>
 * 拦截 /api/*，除放行清单外都要在请求头带 Authorization: Bearer xxx。
 * 校验通过后把 userId、role 写进 UserContext，请求结束清掉。
 * 注册在 web.xml 里。
 */
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (!(request instanceof HttpServletRequest req) || !(response instanceof HttpServletResponse resp)) {
            chain.doFilter(request, response);
            return;
        }
        if ("OPTIONS".equalsIgnoreCase(req.getMethod())) {
            chain.doFilter(request, response);
            return;
        }

        String path = req.getRequestURI();
        String ctx = req.getContextPath();
        if (ctx != null && !ctx.isEmpty() && path.startsWith(ctx)) {
            path = path.substring(ctx.length());
        }

        if (isOpen(path, req.getMethod())) {
            chain.doFilter(request, response);
            return;
        }

        String token = resolveToken(req);
        long[] info = TokenUtil.parse(token, Config.tokenSecret());
        if (info == null) {
            resp.setStatus(401);
            resp.setCharacterEncoding(StandardCharsets.UTF_8.name());
            resp.setContentType("application/json;charset=UTF-8");
            resp.getWriter().write("{\"code\":401,\"msg\":\"登录已失效，请重新登录\",\"data\":null}");
            return;
        }
        UserContext.set(info[0], (int) info[1]);
        try {
            chain.doFilter(request, response);
        } finally {
            UserContext.clear();
        }
    }

    private String resolveToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header != null && !header.isBlank()) {
            String h = header.trim();
            return h.regionMatches(true, 0, "Bearer ", 0, 7) ? h.substring(7).trim() : h;
        }
        return request.getParameter("token");
    }

    /** 免登录：健康检查、注册登录、顾客浏览服装和妆面、心愿墙 */
    private boolean isOpen(String path, String method) {
        if (path.startsWith("/api/user/login") || path.startsWith("/api/user/register")) {
            return true;
        }
        if (path.startsWith("/api/health")) {
            return true;
        }
        if ("GET".equalsIgnoreCase(method)) {
            if (path.startsWith("/api/clothes") || path.startsWith("/api/makeup")) {
                return true;
            }
            if (path.startsWith("/api/wish/wall")) {
                return true;
            }
        }
        return false;
    }
}
