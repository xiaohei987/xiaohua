package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserVideoProgress;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface UserVideoProgressMapper extends BaseMapper<UserVideoProgress> {

    @Select("SELECT * FROM user_video_progress WHERE user_id = #{userId} AND video_id = #{videoId} LIMIT 1")
    UserVideoProgress selectByUserAndVideo(@Param("userId") Integer userId, @Param("videoId") String videoId);

    @Select("SELECT video_id FROM user_video_progress WHERE user_id = #{userId} AND first_watched = 1")
    List<String> selectWatchedVideoIds(@Param("userId") Integer userId);
}
