package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class ResetPasswordRequest {

    @NotBlank(message = "请输入账号")
    @Size(min = 3, max = 50, message = "账号长度需 3 ~ 50 位")
    @Pattern(regexp = "^\\d+$", message = "账号只能包含数字")
    private String username;

    @NotBlank(message = "请输入名字")
    @Size(min = 1, max = 50, message = "名字长度需 1 ~ 50 位")
    private String realName;

    @NotBlank(message = "请输入注册时的手机号")
    @Pattern(regexp = "^1\\d{10}$", message = "手机号格式不正确")
    private String phone;

    @NotBlank(message = "请输入新密码")
    @Size(min = 8, max = 64, message = "密码长度需 8 ~ 64 位")
    @Pattern(regexp = "^(?=.*[A-Za-z])(?=.*\\d).{8,64}$",
             message = "密码需包含字母和数字")
    private String newPassword;
}
