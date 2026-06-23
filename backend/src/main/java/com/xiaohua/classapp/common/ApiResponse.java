package com.xiaohua.classapp.common;

import lombok.Data;

/**
 * 统一响应体
 *  code: 200 成功；非 200 业务错误（沿用 HTTP 风格的状态码）
 *  msg : 提示信息
 *  data: 业务数据
 */
@Data
public class ApiResponse<T> {

    private int code;
    private String msg;
    private T data;

    private ApiResponse(int code, String msg, T data) {
        this.code = code;
        this.msg = msg;
        this.data = data;
    }

    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(200, "ok", data);
    }

    public static <T> ApiResponse<T> ok(String msg, T data) {
        return new ApiResponse<>(200, msg, data);
    }

    public static <T> ApiResponse<T> fail(int code, String msg) {
        return new ApiResponse<>(code, msg, null);
    }

    public static <T> ApiResponse<T> error(int code, String msg) {
        return new ApiResponse<>(code, msg, null);
    }
}
