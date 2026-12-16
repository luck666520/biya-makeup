package com.yb.entity;

import java.time.LocalDateTime;

/**
 * 角色档案：一个用户可以建多份
 */
public class Avatar {

    private Long id;

    /** 所属用户 */
    private Long userId;

    /** 角色名称 */
    private String avatarName;

    /** 角色参考图 */
    private String avatarImg;

    /** 风格标签，逗号分隔 */
    private String styleTag;

    /** 角色设定、避雷要求 */
    private String remark;

    /** 1 自行测量 2 到店测量 */
    private Integer measureType;

    private Integer height;
    private Integer headCir;
    private Integer neckCir;
    private Integer shoulder;
    private Integer bust;
    private Integer waist;
    private Integer hip;
    private Integer upperArm;
    private Integer armLength;
    private Integer backLength;

    /** 预留扩展字段，后续新增维度不必改表 */
    private String extJson;

    private Integer isDeleted;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getAvatarName() {
        return avatarName;
    }

    public void setAvatarName(String avatarName) {
        this.avatarName = avatarName;
    }

    public String getAvatarImg() {
        return avatarImg;
    }

    public void setAvatarImg(String avatarImg) {
        this.avatarImg = avatarImg;
    }

    public String getStyleTag() {
        return styleTag;
    }

    public void setStyleTag(String styleTag) {
        this.styleTag = styleTag;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public Integer getMeasureType() {
        return measureType;
    }

    public void setMeasureType(Integer measureType) {
        this.measureType = measureType;
    }

    public Integer getHeight() {
        return height;
    }

    public void setHeight(Integer height) {
        this.height = height;
    }

    public Integer getHeadCir() {
        return headCir;
    }

    public void setHeadCir(Integer headCir) {
        this.headCir = headCir;
    }

    public Integer getNeckCir() {
        return neckCir;
    }

    public void setNeckCir(Integer neckCir) {
        this.neckCir = neckCir;
    }

    public Integer getShoulder() {
        return shoulder;
    }

    public void setShoulder(Integer shoulder) {
        this.shoulder = shoulder;
    }

    public Integer getBust() {
        return bust;
    }

    public void setBust(Integer bust) {
        this.bust = bust;
    }

    public Integer getWaist() {
        return waist;
    }

    public void setWaist(Integer waist) {
        this.waist = waist;
    }

    public Integer getHip() {
        return hip;
    }

    public void setHip(Integer hip) {
        this.hip = hip;
    }

    public Integer getUpperArm() {
        return upperArm;
    }

    public void setUpperArm(Integer upperArm) {
        this.upperArm = upperArm;
    }

    public Integer getArmLength() {
        return armLength;
    }

    public void setArmLength(Integer armLength) {
        this.armLength = armLength;
    }

    public Integer getBackLength() {
        return backLength;
    }

    public void setBackLength(Integer backLength) {
        this.backLength = backLength;
    }

    public String getExtJson() {
        return extJson;
    }

    public void setExtJson(String extJson) {
        this.extJson = extJson;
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
