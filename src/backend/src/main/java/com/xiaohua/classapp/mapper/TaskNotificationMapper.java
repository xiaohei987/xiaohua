package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.TaskNotification;
import org.apache.ibatis.annotations.Mapper;

import java.time.LocalDate;

@Mapper
public interface TaskNotificationMapper extends BaseMapper<TaskNotification> {

    /** 查询指定用户当天是否已发送过某类型通知 */
    default boolean exists(Integer userId, String type, LocalDate date) {
        return selectCount(new LambdaQueryWrapper<TaskNotification>()
            .eq(TaskNotification::getUserId, userId)
            .eq(TaskNotification::getNotificationType, type)
            .eq(TaskNotification::getNotificationDate, date)) > 0;
    }
}
