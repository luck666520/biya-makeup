package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 用户：顾客 / 化妆师 / 店主
 */
@Data
@TableName("sys_user")
public class SysUser {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 微信 openid，小程序阶段才会有 */
    private String openid;

    /** 昵称 / 登录名 */
    private String username;

    /** 密码哈希，不返回给前端 */
    @JsonIgnore
    private String password;

    private String phone;

    /** 1 顾客 2 化妆师 3 店主 */
    private Integer role;

    private String avatarUrl;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
