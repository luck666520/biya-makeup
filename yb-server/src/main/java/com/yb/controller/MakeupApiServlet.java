package com.yb.controller;

import com.yb.common.R;
import com.yb.common.UserContext;
import com.yb.core.BaseServlet;
import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;
import com.yb.service.MakeupService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 妆面套餐接口 /api/makeup/*
 */
@WebServlet("/api/makeup/*")
public class MakeupApiServlet extends BaseServlet {

    private final MakeupService makeupService = ServiceFactory.makeup();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        String method = req.getMethod().toUpperCase();

        if (seg.size() >= 3 && "category".equals(seg.get(2))) {
            handleCategory(req, resp, method, seg);
            return;
        }
        if (seg.size() == 2) {
            switch (method) {
                case "GET" -> execute(resp, () -> makeupService.listForAdmin(paramLong(req, "categoryId")));
                case "POST" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    return makeupService.create(bean(req, Makeup.class));
                });
                case "PUT" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    makeupService.modify(bean(req, Makeup.class));
                    return null;
                });
                default -> writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }
        if (seg.size() == 3) {
            switch (seg.get(2)) {
                case "list" -> execute(resp, () -> makeupService.listForAdmin(paramLong(req, "categoryId")));
                case "online" -> execute(resp, () -> makeupService.listOnline(paramLong(req, "categoryId")));
                default -> {
                    Long id = segmentLong(req, 2);
                    if ("GET".equals(method)) {
                        execute(resp, () -> makeupService.getById(id));
                    } else if ("DELETE".equals(method)) {
                        execute(resp, () -> {
                            UserContext.requireStaff();
                            makeupService.removeSafely(id);
                            return null;
                        });
                    } else {
                        writeJson(resp, 405, R.fail("不支持的请求方法"));
                    }
                }
            }
            return;
        }
        if (seg.size() == 4 && "online".equals(seg.get(3))) {
            Long id = segmentLong(req, 2);
            execute(resp, () -> {
                UserContext.requireStaff();
                makeupService.changeOnline(id, paramInt(req, "isOnline"));
                return null;
            });
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }

    private void handleCategory(HttpServletRequest req, HttpServletResponse resp, String method,
                                List<String> seg) throws IOException {
        if (seg.size() == 4 && "list".equals(seg.get(3))) {
            execute(resp, makeupService::listCategories);
            return;
        }
        if (seg.size() == 3) {
            switch (method) {
                case "POST" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    return makeupService.createCategory(bean(req, MakeupCategory.class));
                });
                case "PUT" -> execute(resp, () -> {
                    UserContext.requireStaff();
                    makeupService.modifyCategory(bean(req, MakeupCategory.class));
                    return null;
                });
                default -> writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }
        if (seg.size() == 4 && "DELETE".equals(method)) {
            Long id = segmentLong(req, 3);
            execute(resp, () -> {
                UserContext.requireStaff();
                makeupService.removeCategory(id);
                return null;
            });
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
