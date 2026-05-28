package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface UserMapper extends BaseMapper<User> {

    /**
     * 乐观锁更新金币余额
     * @return 影响行数
     */
    @Update("UPDATE users SET coins = #{newBalance}, updated_at = NOW() WHERE id = #{userId} AND (coins = #{oldBalance} OR coins IS NULL)")
    int updateCoins(@Param("userId") Integer userId, @Param("oldBalance") int oldBalance, @Param("newBalance") int newBalance);

    @Update("UPDATE users SET coins = #{coins}, updated_at = NOW() WHERE id = #{userId}")
    int setCoins(@Param("userId") Integer userId, @Param("coins") int coins);
}
