package com.yb.entity;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 定制需求单：顾客描述想演的角色，店员给方案与报价
 */
public class CustomOrder {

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

    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getCustomNo() {
        return customNo;
    }

    public void setCustomNo(String customNo) {
        this.customNo = customNo;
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

    public Integer getCustomType() {
        return customType;
    }

    public void setCustomType(Integer customType) {
        this.customType = customType;
    }

    public String getScene() {
        return scene;
    }

    public void setScene(String scene) {
        this.scene = scene;
    }

    public String getStyleDesc() {
        return styleDesc;
    }

    public void setStyleDesc(String styleDesc) {
        this.styleDesc = styleDesc;
    }

    public String getRefImg() {
        return refImg;
    }

    public void setRefImg(String refImg) {
        this.refImg = refImg;
    }

    public BigDecimal getBudget() {
        return budget;
    }

    public void setBudget(BigDecimal budget) {
        this.budget = budget;
    }

    public LocalDate getExpectDate() {
        return expectDate;
    }

    public void setExpectDate(LocalDate expectDate) {
        this.expectDate = expectDate;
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

    public String getPlanContent() {
        return planContent;
    }

    public void setPlanContent(String planContent) {
        this.planContent = planContent;
    }

    public String getPlanImg() {
        return planImg;
    }

    public void setPlanImg(String planImg) {
        this.planImg = planImg;
    }

    public BigDecimal getQuotePrice() {
        return quotePrice;
    }

    public void setQuotePrice(BigDecimal quotePrice) {
        this.quotePrice = quotePrice;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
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
