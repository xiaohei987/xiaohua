package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AppSetting;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AppSettingMapper extends BaseMapper<AppSetting> {

    @Select("SELECT setting_value FROM app_settings WHERE setting_key = #{key}")
    String selectValueByKey(@Param("key") String key);
}
