package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.TaskEvent;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface TaskEventMapper extends BaseMapper<TaskEvent> {

    /** 用户是否有过任意学习行为（闯关完成/练习完成/AI 提问任一） */
    @Select("SELECT COUNT(*) FROM task_events WHERE user_id = #{userId} "
            + "AND event_type IN ('challenge_complete', 'practice_complete', 'ai_chat')")
    int countLearningActivities(@Param("userId") Integer userId);
}
