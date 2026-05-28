package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.CoinSetting;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface CoinSettingMapper extends BaseMapper<CoinSetting> {

    @Select("SELECT * FROM coin_settings WHERE setting_key = #{key} LIMIT 1")
    CoinSetting selectByKey(@Param("key") String key);
}
