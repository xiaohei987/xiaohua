package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserTask;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;
import java.util.List;

@Mapper
public interface UserTaskMapper extends BaseMapper<UserTask> {

    @Select("SELECT COUNT(*) FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} AND category = #{category}")
    int countByUserAndDate(@Param("userId") Integer userId,
                           @Param("date") LocalDate date,
                           @Param("category") Integer category);

    @Select("SELECT COUNT(*) FROM user_tasks WHERE user_id = #{userId} AND task_week_start = #{weekStart} AND category = #{category}")
    int countByUserAndWeek(@Param("userId") Integer userId,
                           @Param("weekStart") LocalDate weekStart,
                           @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} AND category = #{category} ORDER BY id")
    List<UserTask> selectByUserAndDate(@Param("userId") Integer userId,
                                       @Param("date") LocalDate date,
                                       @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND task_week_start = #{weekStart} AND category = #{category} ORDER BY id")
    List<UserTask> selectByUserAndWeek(@Param("userId") Integer userId,
                                       @Param("weekStart") LocalDate weekStart,
                                       @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND (task_date = #{date} OR task_week_start = #{weekStart}) AND status < 2 ORDER BY id")
    List<UserTask> selectActiveTasks(@Param("userId") Integer userId,
                                     @Param("date") LocalDate date,
                                     @Param("weekStart") LocalDate weekStart);
}
