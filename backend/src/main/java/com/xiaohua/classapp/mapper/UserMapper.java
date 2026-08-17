package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface UserMapper extends BaseMapper<User> {

    /**
     * 原子自增金币余额。数据库行锁串行化并发修改，不依赖事务快照，
     * 从根上消除旧"读-改-写乐观锁"在同一事务内重试必失效的问题。
     * @return 影响行数（0 表示用户不存在）
     */
    @Update("UPDATE users SET coins = COALESCE(coins, 0) + #{delta}, updated_at = NOW() WHERE id = #{userId}")
    int incrementCoins(@Param("userId") Integer userId, @Param("delta") int delta);

    /**
     * 原子扣减金币余额，余额不足时不生效
     * @return 影响行数（0 表示余额不足或用户不存在）
     */
    @Update("UPDATE users SET coins = COALESCE(coins, 0) - #{amount}, updated_at = NOW() WHERE id = #{userId} AND COALESCE(coins, 0) >= #{amount}")
    int decrementCoins(@Param("userId") Integer userId, @Param("amount") int amount);

    /**
     * 加锁读取当前余额（读取最新已提交值，用于金币流水记录）
     */
    @Select("SELECT coins FROM users WHERE id = #{userId} FOR UPDATE")
    Integer selectCoinsForUpdate(@Param("userId") Integer userId);

    @Update("UPDATE users SET coins = #{coins}, updated_at = NOW() WHERE id = #{userId}")
    int setCoins(@Param("userId") Integer userId, @Param("coins") int coins);
}
