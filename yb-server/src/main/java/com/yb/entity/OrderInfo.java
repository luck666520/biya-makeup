package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 普通预约订单
 */
@Data
@TableName("order_info")
public class OrderInfo {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String orderNo;

    private Long userId;

    /** 关联角色档案，可空 */
    private Long avatarId;

    /** 下单时的档案快照（JSON 字符串） */
    private String avatarSnapshot;

    private Long makeupId;

    /** 指定化妆师 */
    private Long artistId;

    private LocalDate orderDate;

    /** 时段，如 09:00-11:00 */
    private String timeSlot;

    private BigDecimal amount;

    /** 0待审核 1已确认 2已改期 3已完成 4已取消 5已驳回 */
    private Integer status;

    private String remark;

    private String rejectReason;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
