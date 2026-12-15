package com.yb.vo;

import com.yb.entity.Clothes;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 订单展示对象，把关联的服装、妆面、档案名都拼好，前端不用再查一遍
 */
@Data
public class OrderVO {

    private Long id;
    private String orderNo;

    private Long userId;
    private String username;

    private Long avatarId;
    private String avatarName;

    private Long makeupId;
    private String makeupName;
    private BigDecimal makeupPrice;

    private Long artistId;

    private LocalDate orderDate;
    private String timeSlot;

    private BigDecimal amount;

    private Integer status;
    private String statusName;

    private String remark;
    private String rejectReason;

    /** 这个订单带的服装 */
    private List<Clothes> clothesList;

    private LocalDateTime createTime;
}
