package com.yb.controller;

import com.yb.common.R;
import com.yb.core.BaseServlet;
import com.yb.dto.OrderCreateDTO;
import com.yb.service.OrderService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

/**
 * 预约订单接口 /api/order/*
 */
@WebServlet("/api/order/*")
public class OrderApiServlet extends BaseServlet {

    private final OrderService orderService = ServiceFactory.order();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        String method = req.getMethod().toUpperCase();

        // /api/order  只有 POST 下单
        if (seg.size() == 2) {
            if ("POST".equals(method)) {
                execute(resp, () -> orderService.create(bean(req, OrderCreateDTO.class)));
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }

        String third = seg.get(2);

        // /api/order/my
        if ("my".equals(third)) {
            execute(resp, () -> orderService.listMine(paramInt(req, "status")));
            return;
        }
        // /api/order/list
        if ("list".equals(third)) {
            execute(resp, () -> orderService.listAll(paramInt(req, "status")));
            return;
        }
        // /api/order/slots?date=2026-12-20
        if ("slots".equals(third)) {
            execute(resp, () -> {
                String date = req.getParameter("date");
                if (date == null || date.isBlank()) {
                    throw new com.yb.common.BizException("要指定查哪一天");
                }
                LocalDate d;
                try {
                    d = LocalDate.parse(date.trim());
                } catch (Exception e) {
                    throw new com.yb.common.BizException("日期格式要是 2026-12-20 这样");
                }
                return orderService.slots(d);
            });
            return;
        }

        // /api/order/{id} 与 /api/order/{id}/动作
        Long id = segmentLong(req, 2);
        if (seg.size() == 3) {
            if ("GET".equals(method)) {
                execute(resp, () -> orderService.detail(id));
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }
        if (seg.size() == 4) {
            switch (seg.get(3)) {
                case "cancel" -> execute(resp, () -> {
                    orderService.cancel(id);
                    return null;
                });
                case "confirm" -> execute(resp, () -> {
                    orderService.confirm(id);
                    return null;
                });
                case "reject" -> execute(resp, () -> {
                    orderService.reject(id, req.getParameter("reason"));
                    return null;
                });
                case "finish" -> execute(resp, () -> {
                    orderService.finish(id);
                    return null;
                });
                default -> writeJson(resp, 404, R.fail("接口不存在"));
            }
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
