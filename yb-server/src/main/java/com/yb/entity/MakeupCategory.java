package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 妆面分类，例如：古风、甜酷、港风
 */
@Data
@TableName("makeup_category")
public class MakeupCategory {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String categoryName;

    private Integer sort;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
