package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserCreditLimit;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Mapper
public interface UserCreditLimitMapper extends BaseMapper<UserCreditLimit> {

    /** 原子增减已用额度（锁定/释放），保证不超卖。 */
    @Update("UPDATE user_credit_limits SET used_limit = used_limit + #{delta}, updated_at=NOW() WHERE user_id=#{userId}")
    int addUsedLimit(@Param("userId") Integer userId, @Param("delta") BigDecimal delta);

    /** 原子提升额度（封顶 maxLimit，level+1）。返回 >0 表示生效。 */
    @Update("UPDATE user_credit_limits SET credit_limit = LEAST(credit_limit + #{step}, #{maxLimit}), level = level + 1, updated_at=NOW() WHERE user_id=#{userId}")
    int increaseLimit(@Param("userId") Integer userId, @Param("step") BigDecimal step, @Param("maxLimit") BigDecimal maxLimit);

    /** 原子降低额度（不低于 0）。 */
    @Update("UPDATE user_credit_limits SET credit_limit = GREATEST(credit_limit - #{penalty}, 0), updated_at=NOW() WHERE user_id=#{userId}")
    int decreaseLimit(@Param("userId") Integer userId, @Param("penalty") BigDecimal penalty);

    /** 设置提现惩罚到期时间（与已有值取较晚者，多次逾期叠加）。 */
    @Update("UPDATE user_credit_limits SET withdraw_ban_until = GREATEST(IFNULL(withdraw_ban_until, '1970-01-01 00:00:00'), #{banUntil}), updated_at=NOW() WHERE user_id=#{userId}")
    int setWithdrawBanUntil(@Param("userId") Integer userId, @Param("banUntil") LocalDateTime banUntil);
}
