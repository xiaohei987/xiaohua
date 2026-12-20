package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 贷款：反向提现式借款——平台先打人民币给用户（复用提现通道），用户用金币分期偿还。
 * 放款到账(Vmq 回调)后 status: pending→active，生成分期计划并开始计息。
 */
@Data
@TableName("loans")
public class Loan {

    @TableId(type = IdType.AUTO)
    private Integer id;

    /** 业务单号 LN{userId}{ms}，兼作 Vmq 订单号 */
    private String loanNo;

    private Integer userId;

    /** 本金（元） */
    private BigDecimal principal;

    /** 周利率快照（0.02=2%） */
    private BigDecimal weeklyRate;

    /** 期限天数 7/14/30 */
    private Integer termDays;

    /** 总利息（元） */
    private BigDecimal totalInterest;

    /** 应还总额（元）= 本金 + 总利息 */
    private BigDecimal totalRepayable;

    /** 实际放款金额（带唯一尾数，供 Vmq 精确匹配） */
    private BigDecimal payAmount;

    private String qrcodeUrl;

    /** alipay/wechat */
    private String channel;

    /** 通知人企业微信 userid 快照（发起时拷贝） */
    private String notifierUserid;

    /** 是否已在 Vmq 成功建单（0/1） */
    private Integer vmqOrderCreated;

    /** Vmq 云端订单号（getOrder 查单 / closeOrder 关单用，null=未建单或云端未返回） */
    private String vmqOrderId;

    /** Vmq 实际放款金额（金额被云端占用偏移时与其请求金额不同，付款与回调校验以此为准） */
    private BigDecimal vmqReallyPrice;

    /** pending/active/repaid/overdue/cancelled */
    private String status;

    private LocalDateTime appliedAt;

    /** 放款超时时间 */
    private LocalDateTime disburseExpireAt;

    /** 放款到账时间（计息起点） */
    private LocalDateTime disbursedAt;

    /** 到期日 */
    private LocalDateTime dueDate;

    /** 首次逾期时刻（结清算提现惩罚期用） */
    private LocalDateTime firstOverdueAt;

    private LocalDateTime repaidAt;

    private LocalDateTime cancelledAt;

    private String failReason;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
