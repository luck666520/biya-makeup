package com.yb.controller;

import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.service.ClothesService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.ApplicationContext;
import org.springframework.web.context.support.WebApplicationContextUtils;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * 服装列表控制器（Servlet + JSP 服务端渲染的完整示范）
 * <p>
 * GET /clothes?categoryId=2
 * 1. Service 查数据库拿上架服装和分类
 * 2. 数据放进 request 域
 * 3. forward 到 clothes.jsp，由 JSTL 在服务端渲染成 HTML
 * <p>
 * 这个页面没有前端 AJAX，HTML 是服务端拼好再发给浏览器的，属于标准的 JSP + Servlet 路线。
 */
@WebServlet(name = "clothesServlet", urlPatterns = "/clothes")
public class ClothesServlet extends HttpServlet {

    private static final String LIST_PAGE = "/clothes.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Long categoryId = parseLong(req.getParameter("categoryId"));

        ClothesService clothesService = bean(req, ClothesService.class);

        List<Clothes> clothesList = clothesService.listOnline(categoryId);
        List<ClothesCategory> categories = clothesService.listCategories();

        // 分类下面挂了几件，页面上直接显示数量，不用再发一次请求
        List<int[]> counts = new ArrayList<>();
        for (ClothesCategory c : categories) {
            counts.add(new int[]{c.getId().intValue(), clothesService.listOnline(c.getId()).size()});
        }

        req.setAttribute("clothesList", clothesList);
        req.setAttribute("categories", categories);
        req.setAttribute("counts", counts);
        req.setAttribute("currentCategoryId", categoryId);
        req.setAttribute("totalOnline", clothesService.listOnline(null).size());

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
