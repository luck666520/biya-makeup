package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 定制单的沟通留言
 */
@Data
@TableName("custom_message")
public class CustomMessage {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 所属定制单 */
    private Long customOrderId;

    /** 发言人的用户 id */
    private Long senderId;

    /** 1 顾客 2 店员 */
    private Integer senderType;

    private String content;

    private String imgUrl;

    /** 店员是否已读 */
    private Integer isRead;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
}
