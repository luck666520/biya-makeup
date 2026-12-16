package com.yb.dto;

/**
 * 注册入参，必填项靠注解兜住，业务规则再在 service 里补
 */
public class RegisterDTO {

    private String username;

    private String password;

    private String phone;

    /** 不填默认顾客(1)，只允许注册顾客或化妆师，店主只能后台开 */
    private Integer role;

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public Integer getRole() {
        return role;
    }

    public void setRole(Integer role) {
        this.role = role;
    }
}
