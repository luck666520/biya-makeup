package com.yb.controller;

import com.yb.common.R;
import com.yb.core.BaseServlet;
import com.yb.core.Json;
import com.yb.entity.WishFeedback;
import com.yb.service.ServiceFactory;
import com.yb.service.WishService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * 心愿墙与意见反馈接口 /api/wish/*
 */
@WebServlet("/api/wish/*")
public class WishApiServlet extends BaseServlet {

    private final WishService wishService = ServiceFactory.wish();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        String method = req.getMethod().toUpperCase();

        if (seg.size() == 2) {
            if ("POST".equals(method)) {
                execute(resp, () -> wishService.create(bean(req, WishFeedback.class)));
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }

        String third = seg.get(2);
        if ("wall".equals(third)) {
            execute(resp, () -> wishService.listWall(paramInt(req, "type")));
            return;
        }
        if ("mine".equals(third)) {
            execute(resp, wishService::listMine);
            return;
        }
        if ("all".equals(third)) {
            execute(resp, () -> wishService.listAll(paramInt(req, "status")));
            return;
        }

        Long id = segmentLong(req, 2);
        if (seg.size() == 3 && "DELETE".equals(method)) {
            execute(resp, () -> {
                wishService.removeMine(id);
                return null;
            });
            return;
        }
        if (seg.size() == 4 && "reply".equals(seg.get(3))) {
            execute(resp, () -> {
                Map<String, Object> body = Json.parseObject(body(req));
                String reply = body.get("reply") == null ? null : body.get("reply").toString();
                wishService.reply(id, reply);
                return null;
            });
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
