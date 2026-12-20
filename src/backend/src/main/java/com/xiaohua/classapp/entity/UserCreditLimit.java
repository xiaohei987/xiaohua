package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 用户信用额度：初始额度管理员配置，按时还清提升、逾期降低；进行中贷款本金占用 used_limit。
 */
@Data
@TableName("user_credit_limits")
public class UserCreditLimit {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** 信用额度（元） */
    private BigDecimal creditLimit;

    /** 已用额度（元）= 进行中贷款未还本金之和 */
    private BigDecimal usedLimit;

    /** 初始基础额度快照 */
    private BigDecimal baseLimit;

    /** 额度等级（每按时还清一笔 +1） */
    private Integer level;

    /** 提现惩罚到期时间（逾期还清后限制提现至此时，多次逾期取较晚者） */
    private LocalDateTime withdrawBanUntil;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
