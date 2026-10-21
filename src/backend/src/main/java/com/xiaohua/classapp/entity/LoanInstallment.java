package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 贷款分期计划：放款成功后按周生成，每期到期自动扣金币，不足则逾期罚息。
 */
@Data
@TableName("loan_installments")
public class LoanInstallment {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer loanId;

    private Integer userId;

    /** 期序号 1..N */
    private Integer installmentNo;

    /** 本期到期日 */
    private LocalDateTime dueAt;

    /** 本期应还本金（元） */
    private BigDecimal principalDue;

    /** 本期应还利息（元） */
    private BigDecimal interestDue;

    /** 累计罚息（元，逾期后按天累加） */
    private BigDecimal penaltyDue;

    /** 本期应还总额（元）= 本金 + 利息 + 罚息 */
    private BigDecimal rmbTotalDue;

    /** 本期应扣金币数 = ceil(rmb_total_due * withdraw_coin_rate) */
    private Integer coinAmount;

    /** 实际已扣金币 */
    private Integer paidCoinAmount;

    /** pending/paid/overdue */
    private String status;

    private LocalDateTime paidAt;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
