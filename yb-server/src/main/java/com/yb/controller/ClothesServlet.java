package com.yb.controller;

import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.service.ClothesService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * 服装列表页（Servlet + JSP 服务端渲染）
 * <p>
 * GET /clothes?categoryId=2
 * 1. Service 查数据库拿上架服装和分类
 * 2. 数据放进 request 域
 * 3. forward 到 clothes.jsp，由 JSTL 在服务端渲染成 HTML
 */
@WebServlet(name = "clothesServlet", urlPatterns = "/clothes")
public class ClothesServlet extends HttpServlet {

    private static final String LIST_PAGE = "/clothes.jsp";

    private final ClothesService clothesService = ServiceFactory.clothes();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Long categoryId = parseLong(req.getParameter("categoryId"));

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
}
