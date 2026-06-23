package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserBankAccount;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface UserBankAccountMapper extends BaseMapper<UserBankAccount> {

    @Update("UPDATE user_bank_accounts SET current_balance = #{balance}, current_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId}")
    int updateCurrentBalance(@Param("userId") Integer userId, @Param("balance") java.math.BigDecimal balance);

    @Update("UPDATE user_bank_accounts SET fixed_balance = #{balance}, fixed_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId}")
    int updateFixedBalance(@Param("userId") Integer userId, @Param("balance") java.math.BigDecimal balance);

    @Update("UPDATE user_bank_accounts SET current_balance = #{newBalance}, current_updated_at = NOW(), updated_at = NOW() WHERE user_id = #{userId} AND current_balance = #{oldBalance}")
    int casUpdateCurrentBalance(@Param("userId") Integer userId, @Param("oldBalance") java.math.BigDecimal oldBalance, @Param("newBalance") java.math.BigDecimal newBalance);

    @Update("UPDATE user_bank_accounts SET next_current_interest_at = #{nextAt}, updated_at = NOW() WHERE user_id = #{userId}")
    int updateNextCurrentInterestAt(@Param("userId") Integer userId, @Param("nextAt") java.time.LocalDateTime nextAt);

    @Update("UPDATE user_bank_accounts SET next_fixed_interest_at = #{nextAt}, updated_at = NOW() WHERE user_id = #{userId}")
    int updateNextFixedInterestAt(@Param("userId") Integer userId, @Param("nextAt") java.time.LocalDateTime nextAt);
}
