package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserLessonCompletion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface UserLessonCompletionMapper extends BaseMapper<UserLessonCompletion> {

    @Select("SELECT COUNT(*) FROM user_lesson_completions WHERE user_id = #{userId} AND lesson_id = #{lessonId}")
    int countByUserAndLesson(@Param("userId") Integer userId, @Param("lessonId") String lessonId);

    @Select("SELECT COUNT(DISTINCT lesson_id) FROM user_lesson_completions WHERE user_id = #{userId}")
    int countDistinctByUser(@Param("userId") Integer userId);

    @Select("SELECT * FROM user_lesson_completions WHERE user_id = #{userId}")
    List<UserLessonCompletion> selectByUserId(@Param("userId") Integer userId);

    @Select("SELECT * FROM user_lesson_completions WHERE user_id = #{userId} AND lesson_id = #{lessonId} LIMIT 1")
    UserLessonCompletion selectByUserAndLesson(@Param("userId") Integer userId, @Param("lessonId") String lessonId);
}
