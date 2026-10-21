package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AiSetting;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AiSettingMapper extends BaseMapper<AiSetting> {

    @Select("SELECT setting_value FROM ai_settings WHERE setting_key = #{key} LIMIT 1")
    String selectValueByKey(@Param("key") String key);
}
