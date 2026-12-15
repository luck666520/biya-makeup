package com.yb.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 注册入参，必填项靠注解兜住，业务规则再在 service 里补
 */
@Data
public class RegisterDTO {

    @NotBlank(message = "请填写账号")
    @Size(min = 4, max = 20, message = "账号请填 4 到 20 个字符")
    private String username;

    @NotBlank(message = "请填写密码")
    @Size(min = 6, max = 20, message = "密码请填 6 到 20 个字符")
    private String password;

    @NotBlank(message = "请填写手机号")
    @Pattern(regexp = "^1[3-9]\\d{9}$", message = "手机号格式不对，请填 11 位手机号")
    private String phone;

    /** 不填默认顾客(1)，只允许注册顾客或化妆师，店主只能后台开 */
    private Integer role;
}
