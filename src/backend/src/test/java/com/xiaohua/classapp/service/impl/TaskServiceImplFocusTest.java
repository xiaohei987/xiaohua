package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.TaskEventMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TaskServiceImplFocusTest {
    @Mock TaskEventMapper events;
    @Mock UserTaskMapper tasks;
    @Mock CoinService coins;
    @Mock CoinSettingService settings;
    @InjectMocks TaskServiceImpl service;

    private UserTask focus(int current) {
        UserTask task = new UserTask();
        task.setId(1);
        task.setUserId(7);
        task.setTaskId("focus-test");
        task.setTaskName("focus");
        task.setTaskType("focus_session");
        task.setTaskDate(LocalDate.now());
        task.setCategory(1);
        task.setStatus(1);
        task.setTargetValue(900);
        task.setCurrentValue(current);
        return task;
    }

    private TaskProgressEventDTO event(int seconds) {
        TaskProgressEventDTO event = new TaskProgressEventDTO();
        event.setEventType("study_time");
        event.setValue(seconds);
        return event;
    }

    @Test void includesSecondsReportedBeforeTaskWasCreated() {
        UserTask task = focus(877);
        when(events.sumStudySeconds(7, task.getTaskDate())).thenReturn(887);
        assertEquals(true, ReflectionTestUtils.invokeMethod(service, "updateTaskProgress", task, event(56)));
        assertEquals(887, task.getCurrentValue());
        assertEquals(1, task.getStatus());
        verifyNoInteractions(coins);
    }

    @Test void reconciliationDoesNotAddTheLatestReportTwice() {
        UserTask task = focus(814);
        when(events.sumStudySeconds(7, task.getTaskDate())).thenReturn(814);
        assertEquals(false, ReflectionTestUtils.invokeMethod(service, "updateTaskProgress", task, event(60)));
        assertEquals(814, task.getCurrentValue());
        verifyNoInteractions(coins);
    }

    @Test void reachingTargetAwardsOnlyWhenCompletionIsClaimed() {
        UserTask task = focus(880);
        when(events.sumStudySeconds(7, task.getTaskDate())).thenReturn(900);
        when(tasks.markCompleted(1)).thenReturn(1);
        when(settings.getValue("task_daily_reward", 2)).thenReturn(2);
        ReflectionTestUtils.invokeMethod(service, "updateTaskProgress", task, event(20));
        ReflectionTestUtils.invokeMethod(service, "updateTaskProgress", task, event(20));
        assertEquals(2, task.getStatus());
        verify(coins, times(1)).addCoins(eq(7), eq(2), eq("task_daily"), eq("focus-test"), anyString());
    }

    @Test void invalidSecondsAreNotPersisted() {
        service.handleProgressEvent(7, event(-60));
        service.handleProgressEvent(7, event(0));
        verifyNoInteractions(events, tasks, coins);
    }

    @Test void lockPrecedesRecordingAndReadingProgress() {
        when(tasks.countCurrentDailyTasks(eq(7), any())).thenReturn(3);
        when(tasks.selectActiveTasks(eq(7), any())).thenReturn(List.of());
        when(tasks.selectActiveWeeklyTasks(eq(7), any())).thenReturn(List.of());
        when(tasks.selectCurrentDailyTasks(eq(7), any())).thenReturn(List.of(focus(0)));
        service.handleProgressEvent(7, event(1));
        var ordered = inOrder(tasks, events);
        ordered.verify(tasks).lockUserTasks(7);
        ordered.verify(events).insert(any(com.xiaohua.classapp.entity.TaskEvent.class));
        ordered.verify(tasks).countCurrentDailyTasks(eq(7), any());
    }
}
