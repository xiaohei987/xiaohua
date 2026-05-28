package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.TaskProgressEventDTO;

import java.util.Map;

public interface TaskService {

    Map<String, Object> getTodayTasks(Integer userId);

    void handleProgressEvent(Integer userId, TaskProgressEventDTO event);
}
