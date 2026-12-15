package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 服装分类，例如：汉服、旗袍、JK、轻婚纱
 */
@Data
@TableName("clothes_category")
public class ClothesCategory {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String categoryName;

    /** 排序，越小越靠前 */
    private Integer sort;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
