package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 用户个人收款码（提现前置条件）：支付宝/微信收款二维码。
 * 同一用户同一渠道仅保留一张（uk_user_channel）。
 */
@Data
@TableName("user_pay_qrcodes")
public class UserPayQrcode {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** alipay/wechat */
    private String channel;

    /** 收款码图片路径，/api/file/download/xxx */
    private String imageUrl;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
