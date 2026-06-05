package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.TaskProgressEventDTO;

import java.util.Map;

public interface TaskService {

    Map<String, Object> getTodayTasks(Integer userId);

    void handleProgressEvent(Integer userId, TaskProgressEventDTO event);

    /** 刷新指定用户当天的所有任务（删除后重新生成） */
    Map<String, Object> refreshTodayTasks(Integer userId);

    /** 更换指定任务为另一个随机任务 */
    Map<String, Object> swapTask(Integer userId, String taskId);
}
