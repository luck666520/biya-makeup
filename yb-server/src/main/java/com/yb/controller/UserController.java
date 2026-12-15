package com.yb.controller;

import com.yb.common.R;
import com.yb.dto.LoginDTO;
import com.yb.dto.RegisterDTO;
import com.yb.service.SysUserService;
import com.yb.vo.LoginVO;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

/**
 * 用户：注册、登录、查当前登录人
 */
@RestController
@RequestMapping("/api/user")
public class UserController {

    private final SysUserService sysUserService;

    public UserController(SysUserService sysUserService) {
        this.sysUserService = sysUserService;
    }

    @PostMapping("/register")
    public R<LoginVO> register(@Valid @RequestBody RegisterDTO dto) {
        return R.ok(sysUserService.register(dto));
    }

    @PostMapping("/login")
    public R<LoginVO> login(@Valid @RequestBody LoginDTO dto) {
        return R.ok(sysUserService.login(dto));
    }

    /** 带 token 访问，返回当前登录用户 */
    @GetMapping("/me")
    public R<LoginVO> me() {
        return R.ok(sysUserService.currentUser());
    }
}
