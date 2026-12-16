package com.yb.service;

import com.yb.dto.LoginDTO;
import com.yb.dto.RegisterDTO;
import com.yb.vo.LoginVO;

public interface SysUserService {

    /** 注册，成功后直接返回登录态 */
    LoginVO register(RegisterDTO dto);

    /** 登录 */
    LoginVO login(LoginDTO dto);

    /** 当前登录用户信息 */
    LoginVO currentUser();
}
