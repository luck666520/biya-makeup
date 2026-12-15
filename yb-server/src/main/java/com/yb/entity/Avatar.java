package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 角色档案：一个用户可以建多份
 */
@Data
@TableName("avatar")
public class Avatar {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 所属用户 */
    private Long userId;

    /** 角色名称 */
    private String avatarName;

    /** 角色参考图 */
    private String avatarImg;

    /** 风格标签，逗号分隔 */
    private String styleTag;

    /** 角色设定、避雷要求 */
    private String remark;

    /** 1 自行测量 2 到店测量 */
    private Integer measureType;

    private Integer height;
    private Integer headCir;
    private Integer neckCir;
    private Integer shoulder;
    private Integer bust;
    private Integer waist;
    private Integer hip;
    private Integer upperArm;
    private Integer armLength;
    private Integer backLength;

    /** 预留扩展字段，后续新增维度不必改表 */
    private String extJson;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
