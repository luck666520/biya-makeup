package com.yb.controller;

import com.yb.dto.LoginDTO;
import com.yb.service.ServiceFactory;
import com.yb.service.SysUserService;
import com.yb.vo.LoginVO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * 登录（Servlet + JSP 写法）
 * <p>
 * GET  /login  → 打开登录页
 * POST /login  → 表单提交，校验通过把登录信息写进 session 再跳首页，失败回登录页带原因
 */
@WebServlet(name = "loginServlet", urlPatterns = "/login")
public class LoginServlet extends HttpServlet {

    private static final String LOGIN_PAGE = "/login.jsp";

    private final SysUserService userService = ServiceFactory.sysUser();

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
            LoginVO vo = userService.login(dto);

            HttpSession session = req.getSession(true);
            session.setAttribute("loginUser", vo);
            // 其它页面还是走 token 调接口，这里把 token 交给前端落进 localStorage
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

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
