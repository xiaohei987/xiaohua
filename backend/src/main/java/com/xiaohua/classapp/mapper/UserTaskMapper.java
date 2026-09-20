package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserTask;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.time.LocalDate;
import java.util.List;

@Mapper
public interface UserTaskMapper extends BaseMapper<UserTask> {

    /** 在事务首次读取前串行化同一用户的任务生成和进度更新。 */
    @Select("SELECT id FROM users WHERE id = #{userId} FOR UPDATE")
    Integer lockUserTasks(@Param("userId") Integer userId);

    @Select("SELECT COUNT(*) FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} AND category = #{category}")
    int countByUserAndDate(@Param("userId") Integer userId,
                           @Param("date") LocalDate date,
                           @Param("category") Integer category);

    @Select("SELECT COUNT(*) FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} " +
            "AND category = 1 AND task_slot IS NOT NULL")
    int countCurrentDailyTasks(@Param("userId") Integer userId,
                               @Param("date") LocalDate date);

    @Select("SELECT COUNT(*) FROM user_tasks WHERE user_id = #{userId} AND task_week_start = #{weekStart} AND category = #{category}")
    int countByUserAndWeek(@Param("userId") Integer userId,
                           @Param("weekStart") LocalDate weekStart,
                           @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} AND category = #{category} ORDER BY id")
    List<UserTask> selectByUserAndDate(@Param("userId") Integer userId,
                                       @Param("date") LocalDate date,
                                       @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND task_date = #{date} " +
            "AND category = 1 AND task_slot IS NOT NULL " +
            "ORDER BY FIELD(task_slot, 'mainline', 'practice', 'review'), id")
    List<UserTask> selectCurrentDailyTasks(@Param("userId") Integer userId,
                                           @Param("date") LocalDate date);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} AND task_week_start = #{weekStart} AND category = #{category} ORDER BY id")
    List<UserTask> selectByUserAndWeek(@Param("userId") Integer userId,
                                       @Param("weekStart") LocalDate weekStart,
                                       @Param("category") Integer category);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} " +
            "AND task_date = #{date} AND category = 1 AND task_slot IS NOT NULL AND status < 2 ORDER BY id")
    List<UserTask> selectActiveTasks(@Param("userId") Integer userId,
                                     @Param("date") LocalDate date);

    @Select("SELECT * FROM user_tasks WHERE user_id = #{userId} " +
            "AND task_week_start = #{weekStart} AND category = 2 AND status < 2 ORDER BY id")
    List<UserTask> selectActiveWeeklyTasks(@Param("userId") Integer userId,
                                           @Param("weekStart") LocalDate weekStart);

    /**
     * 条件更新：仅当任务未完成（status != 2）时标记为已完成。
     * 返回受影响行数：1 表示本次成功抢占完成标记（可发奖），0 表示已被并发完成（不应发奖）。
     */
    @Update("UPDATE user_tasks SET status = 2, completed_at = NOW(), updated_at = NOW() WHERE id = #{id} AND status != 2")
    int markCompleted(@Param("id") Integer id);
}
