package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.MathVideo;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface MathVideoMapper extends BaseMapper<MathVideo> {

    @Select("SELECT * FROM math_videos WHERE video_id = #{videoId} LIMIT 1")
    MathVideo selectByVideoId(@Param("videoId") String videoId);

    @Select("SELECT * FROM math_videos WHERE status = 1 AND grade = #{grade} ORDER BY order_no ASC")
    List<MathVideo> selectByGrade(@Param("grade") Integer grade);
}
