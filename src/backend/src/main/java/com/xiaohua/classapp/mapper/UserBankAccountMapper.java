package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserBankAccount;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface UserBankAccountMapper extends BaseMapper<UserBankAccount> {

    @Update("UPDATE user_bank_accounts SET current_balance = #{balance}, current_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId}")
    int updateCurrentBalance(@Param("userId") Integer userId, @Param("balance") java.math.BigDecimal balance);

    @Update("UPDATE user_bank_accounts SET fixed_balance = #{balance}, fixed_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId}")
    int updateFixedBalance(@Param("userId") Integer userId, @Param("balance") java.math.BigDecimal balance);

    @Update("UPDATE user_bank_accounts SET current_balance = #{newBalance}, current_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId} AND current_balance = #{oldBalance}")
    int casUpdateCurrentBalance(@Param("userId") Integer userId, @Param("oldBalance") java.math.BigDecimal oldBalance, @Param("newBalance") java.math.BigDecimal newBalance);

    /**
     * 行锁读取账户（必须在事务内调用）。
     * 存取款若先读余额再绝对写回，两个并发请求会互相覆盖余额（多提币/少入账），
     * FOR UPDATE 串行化同一账户的并发操作，保证读-算-写原子。
     */
    @Select("SELECT * FROM user_bank_accounts WHERE user_id = #{userId} FOR UPDATE")
    UserBankAccount selectByUserIdForUpdate(@Param("userId") Integer userId);

    @Update("UPDATE user_bank_accounts SET next_current_interest_at = #{nextAt}, updated_at = NOW() WHERE user_id = #{userId}")
    int updateNextCurrentInterestAt(@Param("userId") Integer userId, @Param("nextAt") java.time.LocalDateTime nextAt);

    @Update("UPDATE user_bank_accounts SET next_fixed_interest_at = #{nextAt}, updated_at = NOW() WHERE user_id = #{userId}")
    int updateNextFixedInterestAt(@Param("userId") Integer userId, @Param("nextAt") java.time.LocalDateTime nextAt);
}
