package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 心愿墙与意见反馈
 */
@Data
@TableName("wish_feedback")
public class WishFeedback {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 提交人 */
    private Long userId;

    /** 1 心愿 2 意见反馈 */
    private Integer type;

    private String title;

    private String content;

    private String imgUrl;

    /** 0 待回应 1 已回应 */
    private Integer status;

    /** 店家回复 */
    private String reply;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
