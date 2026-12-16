package com.yb.entity;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 普通预约订单
 */
public class OrderInfo {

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

    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getOrderNo() {
        return orderNo;
    }

    public void setOrderNo(String orderNo) {
        this.orderNo = orderNo;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public Long getAvatarId() {
        return avatarId;
    }

    public void setAvatarId(Long avatarId) {
        this.avatarId = avatarId;
    }

    public String getAvatarSnapshot() {
        return avatarSnapshot;
    }

    public void setAvatarSnapshot(String avatarSnapshot) {
        this.avatarSnapshot = avatarSnapshot;
    }

    public Long getMakeupId() {
        return makeupId;
    }

    public void setMakeupId(Long makeupId) {
        this.makeupId = makeupId;
    }

    public Long getArtistId() {
        return artistId;
    }

    public void setArtistId(Long artistId) {
        this.artistId = artistId;
    }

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

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public String getRejectReason() {
        return rejectReason;
    }

    public void setRejectReason(String rejectReason) {
        this.rejectReason = rejectReason;
    }

    public Integer getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(Integer isDeleted) {
        this.isDeleted = isDeleted;
    }

    public LocalDateTime getCreateTime() {
        return createTime;
    }

    public void setCreateTime(LocalDateTime createTime) {
        this.createTime = createTime;
    }

    public LocalDateTime getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(LocalDateTime updateTime) {
        this.updateTime = updateTime;
    }
}
