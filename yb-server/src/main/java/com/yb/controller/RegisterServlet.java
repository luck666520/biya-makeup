package com.yb.controller;

import com.yb.dto.RegisterDTO;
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
 * 注册控制器（Servlet 写法，配合 login.jsp 的注册页签）
 * <p>
 * POST /register → 校验通过直接建号并写 session，然后跳首页
 */
@WebServlet(name = "registerServlet", urlPatterns = "/register")
public class RegisterServlet extends HttpServlet {

    private static final String LOGIN_PAGE = "/login.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String username = trim(req.getParameter("username"));
        String password = trim(req.getParameter("password"));
        String phone = trim(req.getParameter("phone"));
        String roleParam = trim(req.getParameter("role"));

        RegisterDTO dto = new RegisterDTO();
        dto.setUsername(username);
        dto.setPassword(password);
        dto.setPhone(phone);
        try {
            dto.setRole(roleParam.isEmpty() ? 1 : Integer.parseInt(roleParam));
        } catch (NumberFormatException e) {
            dto.setRole(1);
        }

        try {
            SysUserService userService = bean(req, SysUserService.class);
            LoginVO vo = userService.register(dto);

            HttpSession session = req.getSession(true);
            session.setAttribute("loginUser", vo);
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        } catch (RuntimeException e) {
            String msg = (e.getMessage() == null || e.getMessage().isBlank()) ? "注册没成功，检查一下填写内容" : e.getMessage();
            req.setAttribute("error", msg);
            req.setAttribute("mode", "reg");
            req.setAttribute("username", username);
            req.setAttribute("phone", phone);
            req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
        }
    }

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
