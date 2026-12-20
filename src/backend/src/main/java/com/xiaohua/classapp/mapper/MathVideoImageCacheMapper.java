package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.MathVideoImageCache;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface MathVideoImageCacheMapper extends BaseMapper<MathVideoImageCache> {

    @Select("SELECT * FROM math_video_image_cache WHERE cache_key = #{cacheKey} AND expires_at > NOW() LIMIT 1")
    MathVideoImageCache selectValidByCacheKey(String cacheKey);

    @Select("SELECT * FROM math_video_image_cache WHERE expires_at <= NOW()")
    List<MathVideoImageCache> selectExpired();

    @Delete("DELETE FROM math_video_image_cache WHERE id = #{id}")
    int deleteByIdValue(Long id);
}
