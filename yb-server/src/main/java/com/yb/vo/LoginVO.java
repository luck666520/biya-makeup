package com.yb.vo;

import lombok.Data;

/**
 * 登录成功后返回给前端的东西，不含密码
 */
@Data
public class LoginVO {

    private Long id;
    private String username;
    private String phone;
    private String avatarUrl;

    /** 1 顾客 2 化妆师 3 店主 */
    private Integer role;

    /** 角色中文名，前端直接显示 */
    private String roleName;

    private String token;

    /** token 过期时间戳（毫秒） */
    private Long expireAt;
}
