package com.yb.config;

import com.yb.util.TokenUtil;
import com.yb.common.UserContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.nio.charset.StandardCharsets;

/**
 * 登录拦截：/api/** 下除放行清单外都要带 token
 * token 放在请求头 Authorization: Bearer xxx（也接受直接传 token 参数，方便浏览器里点开调试）
 */
@Component
public class AuthInterceptor implements HandlerInterceptor {

    @Value("${yb.token.secret}")
    private String secret;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) {
            return true;
        }
        // 部署到外部 Tomcat 时会有 context path（如 /yb-server），先剥掉再比对，
        // 这样内嵌（context 为空）和 war 部署（context 为项目名）的判定规则一致
        String path = request.getRequestURI();
        String ctx = request.getContextPath();
        if (ctx != null && !ctx.isEmpty() && path.startsWith(ctx)) {
            path = path.substring(ctx.length());
        }
        String method = request.getMethod();
        if (isOpen(path, method)) {
            return true;
        }

        String token = resolveToken(request);
        long[] info = TokenUtil.parse(token, secret);
        if (info == null) {
            return reject(response);
        }
        UserContext.set(info[0], (int) info[1]);
        return true;
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) {
        UserContext.clear();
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
            // 心愿墙游客也能看，但不能看别人提交的 "我的"
            if (path.startsWith("/api/wish/wall")) {
                return true;
            }
        }
        return false;
    }

    private boolean reject(HttpServletResponse response) throws Exception {
        response.setStatus(401);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"code\":401,\"msg\":\"登录已失效，请重新登录\",\"data\":null}");
        return false;
    }
}
