package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("user_bank_accounts")
public class UserBankAccount {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** 活期存款本金 */
    private BigDecimal currentBalance;

    /** 定期存款本金 */
    private BigDecimal fixedBalance;

    /** 活期余额最后更新时间（用于利息计算） */
    private LocalDateTime currentUpdatedAt;

    /** 定期余额最后更新时间（用于利息计算） */
    private LocalDateTime fixedUpdatedAt;

    /** 下一次活期结息时间 */
    private LocalDateTime nextCurrentInterestAt;

    /** 下一次定期结息时间 */
    private LocalDateTime nextFixedInterestAt;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
