package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.WeComSetting;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface WeComSettingMapper extends BaseMapper<WeComSetting> {

    @Select("SELECT * FROM wecom_settings WHERE setting_key = #{key} LIMIT 1")
    WeComSetting selectByKey(@Param("key") String key);
}
