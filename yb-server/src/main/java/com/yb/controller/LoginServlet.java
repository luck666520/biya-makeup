package com.yb.controller;

import com.yb.dto.LoginDTO;
import com.yb.service.SysUserService;
import com.yb.vo.LoginVO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.context.ApplicationContext;
import org.springframework.web.context.support.WebApplicationContextUtils;

import java.io.IOException;

/**
 * 登录控制器（Servlet 写法，配合 login.jsp）
 * <p>
 * GET  /login  → 打开登录页
 * POST /login  → 表单提交，校验通过把登录信息写进 session 再跳首页，失败回登录页带原因
 * <p>
 * 这里不注入 Spring 的 Controller，直接用 HttpServlet，
 * Service 从 ServletContext 里的 Spring 容器取，所以数据库逻辑一行都不用重写。
 */
@WebServlet(name = "loginServlet", urlPatterns = "/login")
public class LoginServlet extends HttpServlet {

    private static final String LOGIN_PAGE = "/login.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String username = trim(req.getParameter("username"));
        String password = trim(req.getParameter("password"));

        if (username.isEmpty() || password.isEmpty()) {
            back(req, resp, "账号和密码都要填", username);
            return;
        }

        LoginDTO dto = new LoginDTO();
        dto.setUsername(username);
        dto.setPassword(password);

        try {
            SysUserService userService = bean(req, SysUserService.class);
            LoginVO vo = userService.login(dto);

            HttpSession session = req.getSession(true);
            session.setAttribute("loginUser", vo);
            // 前端其余页面还是走 token 调用接口，这里把 token 一并交给 JSP 落进 localStorage
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        } catch (RuntimeException e) {
            String msg = (e.getMessage() == null || e.getMessage().isBlank()) ? "账号或密码不对" : e.getMessage();
            back(req, resp, msg, username);
        }
    }

    private void back(HttpServletRequest req, HttpServletResponse resp, String error, String username)
            throws ServletException, IOException {
        req.setAttribute("error", error);
        req.setAttribute("username", username);
        req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
    }

    /** 从 ServletContext 里取 Spring 容器中的 Bean */
    private <T> T bean(HttpServletRequest req, Class<T> type) {
        ApplicationContext ctx = WebApplicationContextUtils.getWebApplicationContext(req.getServletContext());
        if (ctx == null) {
            throw new IllegalStateException("Spring 容器还没起来，稍后再试");
        }
        return ctx.getBean(type);
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
