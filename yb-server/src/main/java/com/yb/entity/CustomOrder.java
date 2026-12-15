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
 * 定制需求单：顾客描述想演的角色，店员给方案与报价
 */
@Data
@TableName("custom_order")
public class CustomOrder {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 定制单号 */
    private String customNo;

    /** 下单顾客 */
    private Long userId;

    /** 关联的角色档案，可为空 */
    private Long avatarId;

    /** 下单时的档案快照 */
    private String avatarSnapshot;

    /** 1 服装定制 2 整体定制 */
    private Integer customType;

    /** 拍摄场景，如 毕业写真、古风外景 */
    private String scene;

    /** 想要的风格与角色描述 */
    private String styleDesc;

    /** 参考图路径，多个逗号分隔 */
    private String refImg;

    /** 预算 */
    private BigDecimal budget;

    /** 期望完成日期 */
    private LocalDate expectDate;

    /** 店员排定的到店日期 */
    private LocalDate orderDate;

    /** 排定的时段 */
    private String timeSlot;

    /** 店员给的方案说明 */
    private String planContent;

    /** 方案配图 */
    private String planImg;

    /** 报价 */
    private BigDecimal quotePrice;

    /** 0 待受理 1 沟通中 2 已报价 3 已完成 4 已取消 */
    private Integer status;

    @TableLogic
    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
