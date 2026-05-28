package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AppVersion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AppVersionMapper extends BaseMapper<AppVersion> {

    @Select("SELECT * FROM app_versions ORDER BY version_code DESC LIMIT 1")
    AppVersion findLatest();
}
