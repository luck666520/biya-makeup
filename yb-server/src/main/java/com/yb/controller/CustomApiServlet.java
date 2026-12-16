package com.yb.controller;

import com.yb.common.R;
import com.yb.core.BaseServlet;
import com.yb.core.Json;
import com.yb.entity.CustomOrder;
import com.yb.service.CustomService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * 定制需求单接口 /api/custom/*
 */
@WebServlet("/api/custom/*")
public class CustomApiServlet extends BaseServlet {

    private final CustomService customService = ServiceFactory.custom();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        String method = req.getMethod().toUpperCase();

        // /api/custom  POST 提交需求
        if (seg.size() == 2) {
            if ("POST".equals(method)) {
                execute(resp, () -> customService.create(bean(req, CustomOrder.class)));
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }

        String third = seg.get(2);
        if ("list".equals(third)) {
            execute(resp, () -> customService.listMine(paramInt(req, "status")));
            return;
        }
        if ("all".equals(third)) {
            execute(resp, () -> customService.listAll(paramInt(req, "status")));
            return;
        }

        Long id = segmentLong(req, 2);
        // /api/custom/{id}
        if (seg.size() == 3 && "GET".equals(method)) {
            execute(resp, () -> customService.detail(id));
            return;
        }
        // /api/custom/{id}/动作
        if (seg.size() == 4) {
            String action = seg.get(3);
            switch (action) {
                case "cancel" -> execute(resp, () -> {
                    customService.cancel(id);
                    return null;
                });
                case "accept" -> execute(resp, () -> {
                    customService.accept(id);
                    return null;
                });
                case "finish" -> execute(resp, () -> {
                    customService.finish(id);
                    return null;
                });
                case "quote" -> {
                    execute(resp, () -> {
                        Map<String, Object> body = Json.parseObject(body(req));
                        BigDecimal price = null;
                        Object p = body.get("price");
                        if (p != null && !p.toString().isBlank()) {
                            price = new BigDecimal(p.toString());
                        }
                        String plan = body.get("plan") == null ? null : body.get("plan").toString();
                        LocalDate orderDate = null;
                        Object od = body.get("orderDate");
                        if (od != null && !od.toString().isBlank()) {
                            orderDate = LocalDate.parse(od.toString());
                        }
                        String timeSlot = body.get("timeSlot") == null ? null : body.get("timeSlot").toString();
                        customService.quote(id, price, plan, orderDate, timeSlot);
                        return null;
                    });
                    return;
                }
                case "messages" -> {
                    if ("GET".equals(method)) {
                        execute(resp, () -> customService.listMessages(id));
                    } else if ("POST".equals(method)) {
                        execute(resp, () -> {
                            Map<String, Object> body = Json.parseObject(body(req));
                            String content = body.get("content") == null ? null : body.get("content").toString();
                            String imgUrl = body.get("imgUrl") == null ? null : body.get("imgUrl").toString();
                            return customService.addMessage(id, content, imgUrl);
                        });
                    } else {
                        writeJson(resp, 405, R.fail("不支持的请求方法"));
                    }
                    return;
                }
                default -> writeJson(resp, 404, R.fail("接口不存在"));
            }
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
