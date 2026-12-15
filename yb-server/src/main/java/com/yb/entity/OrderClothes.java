package com.yb.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 订单与服装的关联，一个订单可以带多件衣服
 */
@Data
@TableName("order_clothes")
public class OrderClothes {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long orderId;

    private Long clothesId;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
}
