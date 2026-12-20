package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.TaskEvent;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;

@Mapper
public interface TaskEventMapper extends BaseMapper<TaskEvent> {

    /** 按当天已接收的秒数重建累计值，包含任务生成前的学习记录。 */
    @Select("SELECT COALESCE(SUM(value), 0) FROM task_events WHERE user_id = #{userId} "
            + "AND event_date = #{eventDate} AND event_type = 'study_time' AND value > 0")
    int sumStudySeconds(@Param("userId") Integer userId,
                        @Param("eventDate") LocalDate eventDate);

    /** 用户是否有过任意学习行为（闯关完成/练习完成/AI 提问任一） */
    @Select("SELECT COUNT(*) FROM task_events WHERE user_id = #{userId} "
            + "AND event_type IN ('challenge_complete', 'practice_complete', 'ai_chat')")
    int countLearningActivities(@Param("userId") Integer userId);

    /** 统计用户当天完成过的不同学习模块数量，用于多样练习任务。 */
    @Select("SELECT COUNT(DISTINCT ref_id) FROM task_events "
            + "WHERE user_id = #{userId} AND event_date = #{eventDate} "
            + "AND event_type = 'learning_session' AND ref_id IS NOT NULL")
    int countDistinctLearningModules(@Param("userId") Integer userId,
                                     @Param("eventDate") LocalDate eventDate);
}
