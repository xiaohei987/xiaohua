package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ActiveEffect;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface ActiveEffectMapper extends BaseMapper<ActiveEffect> {

    @Select("SELECT * FROM user_active_effects WHERE user_id = #{userId} AND effect_type = #{effectType} AND is_active = 1 AND expires_at > NOW() LIMIT 1")
    ActiveEffect selectActive(@Param("userId") Integer userId, @Param("effectType") String effectType);

    @Update("UPDATE user_active_effects SET is_active = 0 WHERE user_id = #{userId} AND effect_type = #{effectType} AND is_active = 1 AND expires_at <= NOW()")
    int expireUserEffects(@Param("userId") Integer userId, @Param("effectType") String effectType);

    @Update("UPDATE user_active_effects SET is_active = 0 WHERE is_active = 1 AND expires_at <= NOW()")
    int expireAll();
}
