package com.yb.controller;

import com.yb.common.R;
import com.yb.core.BaseServlet;
import com.yb.dto.LoginDTO;
import com.yb.dto.RegisterDTO;
import com.yb.service.ServiceFactory;
import com.yb.service.SysUserService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * 用户接口：/api/user/register、/api/user/login、/api/user/me
 */
@WebServlet("/api/user/*")
public class UserApiServlet extends BaseServlet {

    private final SysUserService sysUserService = ServiceFactory.sysUser();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = segments(req).size() >= 3 ? segments(req).get(2) : "";
        String method = req.getMethod().toUpperCase();

        if ("register".equals(action) && "POST".equals(method)) {
            execute(resp, () -> sysUserService.register(bean(req, RegisterDTO.class)));
            return;
        }
        if ("login".equals(action) && "POST".equals(method)) {
            execute(resp, () -> sysUserService.login(bean(req, LoginDTO.class)));
            return;
        }
        if ("me".equals(action) && "GET".equals(method)) {
            execute(resp, sysUserService::currentUser);
            return;
        }
        writeJson(resp, 404, R.fail("接口不存在"));
    }
}
