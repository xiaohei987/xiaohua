package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class LoginRequest {

    @NotBlank(message = "请输入账号")
    @Size(min = 3, max = 50, message = "账号长度需 3 ~ 50 位")
    private String username;

    @NotBlank(message = "请输入密码")
    private String password;
}
