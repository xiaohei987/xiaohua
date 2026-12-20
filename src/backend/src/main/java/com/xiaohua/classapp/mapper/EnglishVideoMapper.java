package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.EnglishVideo;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface EnglishVideoMapper extends BaseMapper<EnglishVideo> {
    @Select("SELECT * FROM english_videos WHERE video_id = #{videoId} LIMIT 1")
    EnglishVideo selectByVideoId(@Param("videoId") String videoId);

    @Select("SELECT * FROM english_videos WHERE status = 1 ORDER BY order_no ASC")
    List<EnglishVideo> selectAll();
}
