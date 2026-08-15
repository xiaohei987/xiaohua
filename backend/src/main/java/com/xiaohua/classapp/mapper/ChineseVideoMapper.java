package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ChineseVideo;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ChineseVideoMapper extends BaseMapper<ChineseVideo> {

    @Select("SELECT * FROM chinese_videos WHERE video_id = #{videoId} LIMIT 1")
    ChineseVideo selectByVideoId(@Param("videoId") String videoId);

    @Select("SELECT * FROM chinese_videos WHERE status = 1 ORDER BY order_no ASC")
    List<ChineseVideo> selectAll();
}
