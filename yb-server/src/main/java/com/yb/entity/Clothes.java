package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 服装
 */
@Data
@TableName("clothes")
public class Clothes {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 所属分类 */
    private Long categoryId;

    /** 服装名称 */
    private String clothesName;

    /** 封面图 */
    private String coverImg;

    /** 多图，逗号分隔 */
    private String imgList;

    /** 尺码说明 */
    private String sizeInfo;

    /** 风格标签，逗号分隔 */
    private String styleTag;

    /** 租用价，一套一档期的价格 */
    private BigDecimal price;

    /** 描述 */
    private String description;

    /** 0 空闲 1 清洗中 2 维修中 */
    private Integer status;

    /** 0 下架 1 上架 */
    private Integer isOnline;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
