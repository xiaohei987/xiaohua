package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AntiCheatSpeechResult;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AntiCheatSpeechResultMapper extends BaseMapper<AntiCheatSpeechResult> {
    @Select("SELECT * FROM anti_cheat_speech_results WHERE speech_result_id = #{id} LIMIT 1")
    AntiCheatSpeechResult selectByResultId(@Param("id") String id);
}
