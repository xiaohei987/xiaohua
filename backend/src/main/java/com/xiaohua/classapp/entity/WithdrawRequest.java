package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 提现申请：用户把金币提现成人民币，由绑定的企业微信通知人扫码付款，
 * 到账由 Vmq 监控端捕获后回调 /api/withdraw/notify 标记成功。
 */
@Data
@TableName("withdraw_requests")
public class WithdrawRequest {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** 提现金币数（必须为兑换比例的倍数，即整数元） */
    private Integer coinAmount;

    /** 基础应付金额（整数元） */
    private BigDecimal baseAmount;

    /** 实际应付金额（base + 唯一尾数，供 Vmq 精确匹配订单，避免多用户撞单） */
    private BigDecimal payAmount;

    /** Vmq 订单号（唯一，传给 Vmq 建单，回调按此匹配） */
    private String orderId;

    /** 当时使用的收款码图片路径 */
    private String qrcodeUrl;

    /** alipay/wechat */
    private String channel;

    /** pending/paid/failed/cancelled */
    private String status;

    /** 通知人企业微信 userid 快照（发起时拷贝，避免后续改动影响） */
    private String notifierUserid;

    /** 是否已在 Vmq 成功建单（0/1） */
    private Integer vmqOrderCreated;

    /** Vmq 云端订单号（getOrder 查单 / closeOrder 关单用，null=未建单或云端未返回） */
    private String vmqOrderId;

    /** Vmq 实际应付金额（金额被云端占用偏移时与其请求金额不同，付款与回调校验以此为准） */
    private BigDecimal vmqReallyPrice;

    private LocalDateTime createdAt;

    /** 超时时间（created_at + 超时小时数） */
    private LocalDateTime expireAt;

    /** 实际到账/标记成功时间 */
    private LocalDateTime paidAt;

    /** 失败/取消原因 */
    private String failReason;
}
