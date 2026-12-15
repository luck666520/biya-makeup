package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 妆面套餐
 */
@Data
@TableName("makeup")
public class Makeup {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long categoryId;

    /** 套餐名称 */
    private String makeupName;

    private String coverImg;

    /** 多图，逗号分隔 */
    private String imgList;

    private String styleTag;

    /** 预估时长（分钟） */
    private Integer duration;

    /** 标价 */
    private BigDecimal price;

    private String description;

    /** 0 下架 1 上架 */
    private Integer isOnline;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
