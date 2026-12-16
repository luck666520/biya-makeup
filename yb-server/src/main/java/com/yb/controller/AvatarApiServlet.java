package com.yb.controller;

import com.yb.common.R;
import com.yb.common.UserContext;
import com.yb.core.BaseServlet;
import com.yb.entity.Avatar;
import com.yb.service.AvatarService;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 角色档案接口 /api/avatar/*：归属人从登录态取，前端传的 userId 不认
 */
@WebServlet("/api/avatar/*")
public class AvatarApiServlet extends BaseServlet {

    private final AvatarService avatarService = ServiceFactory.avatar();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<String> seg = segments(req);
        String method = req.getMethod().toUpperCase();

        // /api/avatar/list
        if (seg.size() == 3 && "list".equals(seg.get(2)) && "GET".equals(method)) {
            execute(resp, () -> avatarService.listByUser(UserContext.requireUserId()));
            return;
        }
        // /api/avatar  （POST 新建 / PUT 修改）
        if (seg.size() == 2) {
            if ("POST".equals(method)) {
                execute(resp, () -> avatarService.create(bean(req, Avatar.class)));
            } else if ("PUT".equals(method)) {
                execute(resp, () -> {
                    avatarService.modify(bean(req, Avatar.class));
                    return null;
                });
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }
        // /api/avatar/{id}
        if (seg.size() == 3) {
            Long id = segmentLong(req, 2);
            if ("GET".equals(method)) {
                execute(resp, () -> avatarService.getOwned(id));
            } else if ("DELETE".equals(method)) {
                execute(resp, () -> {
                    avatarService.removeSafely(id);
                    return null;
                });
            } else {
                writeJson(resp, 405, R.fail("不支持的请求方法"));
            }
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
