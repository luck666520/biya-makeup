package com.yb.controller;

import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;
import com.yb.service.MakeupService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.ApplicationContext;
import org.springframework.web.context.support.WebApplicationContextUtils;

import java.io.IOException;
import java.util.List;

/**
 * 妆面列表控制器（Servlet + JSP 服务端渲染）
 * <p>
 * GET /makeup?categoryId=1 → 查上架妆面 → forward 到 makeup.jsp 用 JSTL 渲染
 */
@WebServlet(name = "makeupServlet", urlPatterns = "/makeup")
public class MakeupServlet extends HttpServlet {

    private static final String LIST_PAGE = "/makeup.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Long categoryId = parseLong(req.getParameter("categoryId"));

        MakeupService makeupService = bean(req, MakeupService.class);
        List<Makeup> makeupList = makeupService.listOnline(categoryId);
        List<MakeupCategory> categories = makeupService.listCategories();

        req.setAttribute("makeupList", makeupList);
        req.setAttribute("categories", categories);
        req.setAttribute("currentCategoryId", categoryId);
        req.setAttribute("totalOnline", makeupService.listOnline(null).size());

        req.getRequestDispatcher(LIST_PAGE).forward(req, resp);
    }

    private Long parseLong(String s) {
        if (s == null || s.isBlank()) {
            return null;
        }
        try {
            return Long.parseLong(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private <T> T bean(HttpServletRequest req, Class<T> type) {
        ApplicationContext ctx = WebApplicationContextUtils.getWebApplicationContext(req.getServletContext());
        if (ctx == null) {
            throw new IllegalStateException("Spring 容器还没起来，稍后再试");
        }
        return ctx.getBean(type);
    }
}
