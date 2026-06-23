package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("bank_transactions")
public class BankTransaction {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** 交易类型: deposit/withdraw/transfer_out/interest_current/interest_fixed */
    private String txType;

    /** 账户类型: current/fixed */
    private String accountType;

    /** 交易金额（正数） */
    private BigDecimal amount;

    /** 手续费 */
    private BigDecimal fee;

    /** 结息金额（利息结算时） */
    private BigDecimal interestEarned;

    /** 该账户变动后余额 */
    private BigDecimal balanceAfter;

    /** 交易描述 */
    private String description;

    private LocalDateTime createdAt;
}
