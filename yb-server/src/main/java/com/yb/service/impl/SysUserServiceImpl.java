package com.yb.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.common.PasswordUtil;
import com.yb.common.TokenUtil;
import com.yb.common.UserContext;
import com.yb.dto.LoginDTO;
import com.yb.dto.RegisterDTO;
import com.yb.entity.SysUser;
import com.yb.mapper.SysUserMapper;
import com.yb.service.SysUserService;
import com.yb.vo.LoginVO;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {

    @Value("${yb.token.secret}")
    private String secret;

    @Value("${yb.token.expire-hours:168}")
    private long expireHours;

    @Override
    public LoginVO register(RegisterDTO dto) {
        String username = dto.getUsername().trim();
        String phone = dto.getPhone().trim();

        Integer role = dto.getRole();
        if (role == null) {
            role = 1;
        }
        if (role != 1 && role != 2) {
            throw new BizException("注册只能选顾客或化妆师，店主账号需要后台开通");
        }

        // 账号不能重名
        long sameName = count(Wrappers.<SysUser>lambdaQuery().eq(SysUser::getUsername, username));
        if (sameName > 0) {
            throw new BizException("这个账号已经有人用了，换一个吧");
        }
        // 一个手机号只能注册一次
        long samePhone = count(Wrappers.<SysUser>lambdaQuery().eq(SysUser::getPhone, phone));
        if (samePhone > 0) {
            throw new BizException("这个手机号已经注册过了，直接登录就行");
        }

        SysUser user = new SysUser();
        user.setUsername(username);
        user.setPhone(phone);
        user.setRole(role);
        user.setPassword(PasswordUtil.hash(dto.getPassword()));
        save(user);

        SysUser saved = getById(user.getId());
        return buildLogin(saved);
    }

    @Override
    public LoginVO login(LoginDTO dto) {
        String username = dto.getUsername().trim();
        SysUser user = getOne(Wrappers.<SysUser>lambdaQuery().eq(SysUser::getUsername, username), false);
        if (user == null) {
            throw new BizException("账号或密码不对");
        }
        if (!StringUtils.hasText(user.getPassword())) {
            throw new BizException("这个账号还没有设置密码，请联系店主开通");
        }
        if (!PasswordUtil.verify(dto.getPassword(), user.getPassword())) {
            throw new BizException("账号或密码不对");
        }
        return buildLogin(user);
    }

    @Override
    public LoginVO currentUser() {
        Long userId = UserContext.requireUserId();
        SysUser user = getById(userId);
        if (user == null) {
            throw new BizException("账号不存在或已被删除");
        }
        LoginVO vo = buildLogin(user);
        // 查自己信息不重新发 token，前端手里那个继续用
        vo.setToken(null);
        vo.setExpireAt(null);
        return vo;
    }

    /** 组装返回体，顺便签一个 token */
    private LoginVO buildLogin(SysUser user) {
        long ttl = expireHours * 60L * 60L * 1000L;
        String token = TokenUtil.create(user.getId(), user.getRole() == null ? 1 : user.getRole(), ttl, secret);

        LoginVO vo = new LoginVO();
        vo.setId(user.getId());
        vo.setUsername(user.getUsername());
        vo.setPhone(user.getPhone());
        vo.setAvatarUrl(user.getAvatarUrl());
        vo.setRole(user.getRole());
        vo.setRoleName(roleName(user.getRole()));
        vo.setToken(token);
        vo.setExpireAt(System.currentTimeMillis() + ttl);
        return vo;
    }

    private String roleName(Integer role) {
        if (role == null) {
            return "顾客";
        }
        return switch (role) {
            case 2 -> "化妆师";
            case 3 -> "店主";
            default -> "顾客";
        };
    }
}
