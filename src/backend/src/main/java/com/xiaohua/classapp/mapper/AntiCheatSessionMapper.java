package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AntiCheatSession;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AntiCheatSessionMapper extends BaseMapper<AntiCheatSession> {
    @Select("SELECT * FROM anti_cheat_sessions WHERE session_id = #{sessionId} FOR UPDATE")
    AntiCheatSession selectForUpdate(@Param("sessionId") String sessionId);
}
