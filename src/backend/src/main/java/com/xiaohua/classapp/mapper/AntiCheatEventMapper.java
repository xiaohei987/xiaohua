package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AntiCheatEvent;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AntiCheatEventMapper extends BaseMapper<AntiCheatEvent> {
    @Select("SELECT * FROM anti_cheat_events WHERE event_id = #{eventId} LIMIT 1")
    AntiCheatEvent selectByEventId(@Param("eventId") String eventId);
}
