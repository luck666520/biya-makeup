package com.yb.dto;

import java.time.LocalDate;
import java.util.List;

/**
 * 顾客下单入参
 */
public class OrderCreateDTO {

    private LocalDate orderDate;

    private String timeSlot;

    /** 用哪份角色档案，可以不选 */
    private Long avatarId;

    /** 选的妆面套餐，可以不选 */
    private Long makeupId;

    /** 选的服装，可以多件 */
    private List<Long> clothesIds;

    private String remark;

    public LocalDate getOrderDate() {
        return orderDate;
    }

    public void setOrderDate(LocalDate orderDate) {
        this.orderDate = orderDate;
    }

    public String getTimeSlot() {
        return timeSlot;
    }

    public void setTimeSlot(String timeSlot) {
        this.timeSlot = timeSlot;
    }

    public Long getAvatarId() {
        return avatarId;
    }

    public void setAvatarId(Long avatarId) {
        this.avatarId = avatarId;
    }

    public Long getMakeupId() {
        return makeupId;
    }

    public void setMakeupId(Long makeupId) {
        this.makeupId = makeupId;
    }

    public List<Long> getClothesIds() {
        return clothesIds;
    }

    public void setClothesIds(List<Long> clothesIds) {
        this.clothesIds = clothesIds;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }
}
