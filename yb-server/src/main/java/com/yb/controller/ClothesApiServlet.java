package com.yb.controller;

import com.yb.common.UserContext;
import com.yb.core.BaseServlet;
import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.service.ClothesService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 服装接口
 * <p>
 * 一个 Servlet 顶原来一个 Controller：/api/clothes/* 全部路径在这里按
 * 「请求方法 + 路径段」分发，返回的 JSON 结构还是原来的 {code,msg,data}。
 */
@WebServlet("/api/clothes/*")
public class ClothesApiServlet extends BaseServlet {

    private final ClothesService clothesService = ServiceFactory.clothes();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        // seg[0]=api seg[1]=clothes，后面是业务路径
        String method = req.getMethod().toUpperCase();

        try {
            if (seg.size() >= 4 && "category".equals(seg.get(2))) {
                handleCategory(req, resp, method, seg);
                return;
            }
            if (seg.size() == 2) {
                switch (method) {
                    case "GET" -> execute(resp, () -> clothesService.listForAdmin(paramLong(req, "categoryId")));
                    case "POST" -> execute(resp, () -> {
                        UserContext.requireStaff();
                        return clothesService.create(bean(req, Clothes.class));
                    });
                    case "PUT" -> execute(resp, () -> {
                        UserContext.requireStaff();
                        clothesService.modify(bean(req, Clothes.class));
                        return null;
                    });
                    default -> writeJson(resp, 405, com.yb.common.R.fail("不支持的请求方法"));
                }
                return;
            }
            if (seg.size() == 3) {
                switch (seg.get(2)) {
                    case "list" -> execute(resp, () -> clothesService.listForAdmin(paramLong(req, "categoryId")));
                    case "online" -> execute(resp, () -> clothesService.listOnline(paramLong(req, "categoryId")));
                    default -> {
                        Long id = segmentLong(req, 2);
                        if ("GET".equals(method)) {
                            execute(resp, () -> clothesService.getById(id));
                        } else if ("DELETE".equals(method)) {
                            execute(resp, () -> {
                                UserContext.requireStaff();
                                clothesService.removeSafely(id);
                                return null;
                            });
                        } else {
                            writeJson(resp, 405, com.yb.common.R.fail("不支持的请求方法"));
                        }
                    }
                }
                return;
            }
            if (seg.size() == 4) {
                Long id = segmentLong(req, 2);
                switch (seg.get(3)) {
                    case "online" -> execute(resp, () -> {
                        UserContext.requireStaff();
                        clothesService.changeOnline(id, paramInt(req, "isOnline"));
                        return null;
                    });
                    case "status" -> execute(resp, () -> {
                        UserContext.requireStaff();
                        clothesService.changeStatus(id, paramInt(req, "status"));
                        return null;
                    });
                    default -> writeJson(resp, 404, com.yb.common.R.fail("接口不存在"));
                }
                return;
            }
            writeJson(resp, 404, com.yb.common.R.fail("接口不存在"));
        } catch (Exception e) {
            writeJson(resp, 500, com.yb.common.R.fail(500, "服务器开小差了：" + e.getMessage()));
        }
    }

    private void handleCategory(HttpServletRequest req, HttpServletResponse resp, String method,
                                List<String> seg) throws IOException {
        // /api/clothes/category/list
        if (seg.size() == 4 && "list".equals(seg.get(3))) {
            execute(resp, clothesService::listCategories);
            return;
        }
        // /api/clothes/category
        if (seg.size() == 3) {
            switch (method) {
                case "POST" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    return clothesService.createCategory(bean(req, ClothesCategory.class));
                });
                case "PUT" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    clothesService.modifyCategory(bean(req, ClothesCategory.class));
                    return null;
                });
                default -> writeJson(resp, 405, com.yb.common.R.fail("不支持的请求方法"));
            }
            return;
        }
        // /api/clothes/category/{id}
        if (seg.size() == 4 && "DELETE".equals(method)) {
            Long id = segmentLong(req, 3);
            execute(resp, () -> {
                UserContext.requireStaff();
                clothesService.removeCategory(id);
                return null;
            });
            return;
        }
        writeJson(resp, 404, com.yb.common.R.fail("接口不存在"));
    }
}
