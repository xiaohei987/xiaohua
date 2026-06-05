package com.xiaohua.classapp.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.entity.TaskNotification;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.mapper.TaskNotificationMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

/**
 * 企业微信定时提醒服务。
 *
 * 每天凌晨 00:00 检查所有学生前一天的任务完成情况：
 * - 全部完成 → 推送 🎉 通知到 touser 配置账号
 * - 有未完成 → 私信提醒该学生本人（需绑定 wecom_userid）
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class WeComReminderService {

    private final UserMapper userMapper;
    private final UserTaskMapper userTaskMapper;
    private final DailyCheckinMapper dailyCheckinMapper;
    private final TaskNotificationMapper taskNotificationMapper;
    private final WeComAppService weComAppService;

    /** 可配置的截图打卡类型 */
    private static final Set<String> CHECKIN_TYPES = Set.of("duolingo", "beiwords");

    @Scheduled(cron = "0 0 0 * * ?")
    public void dailyReport() {
        log.info("开始执行每日任务完成情况检查...");
        LocalDate yesterday = LocalDate.now().minusDays(1);
        LocalDate weekStart = yesterday.with(DayOfWeek.MONDAY);

        // 查询所有正常学生
        List<User> students = userMapper.selectList(
            new LambdaQueryWrapper<User>()
                .eq(User::getRole, "student")
                .eq(User::getStatus, 1)
        );

        if (students.isEmpty()) {
            log.info("没有需要检查的学生");
            return;
        }

        int completedCount = 0;
        int missedCount = 0;
        StringBuilder completionMsg = new StringBuilder();

        for (User student : students) {
            try {
                boolean allDone = checkStudentCompletion(student, yesterday, weekStart);
                if (allDone) {
                    completedCount++;
                    // 发送完成通知到 touser
                    String msg = buildCompletionMessage(student, yesterday);
                    weComAppService.sendTextToAccountsAsync(msg);
                    log.debug("学生 {} 前一天全部完成", student.getRealName());
                } else {
                    missedCount++;
                    // 私信提醒学生本人
                    String reminder = buildReminderMessage(student, yesterday);
                    String wecomUserid = student.getWecomUserid();
                    if (wecomUserid != null && !wecomUserid.isEmpty()) {
                        weComAppService.sendTextToUserAsync(reminder, wecomUserid);
                        log.debug("已私信提醒学生 {} ({})", student.getRealName(), wecomUserid);
                    } else {
                        log.info("学生 {} 未绑定 wecom_userid，跳过私信提醒", student.getRealName());
                    }
                }

                // 记录已发送
                markNotified(student.getId().intValue(), "daily_report", yesterday);

            } catch (Exception e) {
                log.warn("检查学生 {} 任务完成情况失败: {}", student.getId(), e.getMessage());
            }
        }

        log.info("每日报告完成：共 {} 名学生，{} 人完成，{} 人未完成",
            students.size(), completedCount, missedCount);
    }

    /**
     * 检查单个学生前一天是否全部完成任务。
     * 只检查实际拥有的任务类型。
     */
    private boolean checkStudentCompletion(User student, LocalDate date, LocalDate weekStart) {
        Integer userId = student.getId().intValue();

        // 查询每日任务
        List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, date, 1);
        boolean dailyDone = dailyTasks.isEmpty()
            || dailyTasks.stream().allMatch(t -> t.getStatus() != null && t.getStatus() == 2);
        if (!dailyDone) return false;

        // 查询每周任务
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);
        boolean weeklyDone = weeklyTasks.isEmpty()
            || weeklyTasks.stream().allMatch(t -> t.getStatus() != null && t.getStatus() == 2);
        if (!weeklyDone) return false;

        // 检查截图打卡
        for (String type : CHECKIN_TYPES) {
            long count = dailyCheckinMapper.selectCount(
                new LambdaQueryWrapper<DailyCheckin>()
                    .eq(DailyCheckin::getUserId, userId)
                    .eq(DailyCheckin::getCheckinDate, date)
                    .eq(DailyCheckin::getCheckinType, type)
            );
            if (count == 0) return false;
        }

        return true;
    }

    /**
     * 组装完成通知文案（发送到 touser）
     */
    private String buildCompletionMessage(User student, LocalDate date) {
        Integer userId = student.getId().intValue();
        LocalDate weekStart = date.with(DayOfWeek.MONDAY);
        String name = student.getRealName() != null ? student.getRealName() : ("用户" + userId);

        List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, date, 1);
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);

        StringBuilder sb = new StringBuilder();
        sb.append("🎉 昨日任务完成报告 — ").append(date).append("\n\n");
        sb.append(name).append(" 同学完成了昨天的全部任务！\n");
        if (!dailyTasks.isEmpty()) {
            long done = dailyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
            sb.append("✅ 每日任务：").append(done).append("/").append(dailyTasks.size()).append("\n");
        }
        if (!weeklyTasks.isEmpty()) {
            long done = weeklyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
            sb.append("✅ 每周任务：").append(done).append("/").append(weeklyTasks.size()).append("\n");
        }
        sb.append("✅ 截图打卡：全部完成\n");
        sb.append("💪 继续保持！");

        return sb.toString();
    }

    /**
     * 组装未完成提醒文案（私信给学生本人）
     */
    private String buildReminderMessage(User student, LocalDate date) {
        Integer userId = student.getId().intValue();
        LocalDate weekStart = date.with(DayOfWeek.MONDAY);
        String name = student.getRealName() != null ? student.getRealName() : ("用户" + userId);

        List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, date, 1);
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);

        StringBuilder sb = new StringBuilder();
        sb.append("⚠️ 昨日任务提醒\n\n");
        sb.append(name).append("同学，你昨天还有任务没完成哦：\n");

        if (!dailyTasks.isEmpty()) {
            long done = dailyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
            long total = dailyTasks.size();
            sb.append("❌ 每日任务：").append(done).append("/").append(total).append(" 未完成\n");
        }
        if (!weeklyTasks.isEmpty()) {
            long done = weeklyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
            long total = weeklyTasks.size();
            sb.append("❌ 每周任务：").append(done).append("/").append(total).append(" 未完成\n");
        }
        for (String type : CHECKIN_TYPES) {
            long count = dailyCheckinMapper.selectCount(
                new LambdaQueryWrapper<DailyCheckin>()
                    .eq(DailyCheckin::getUserId, userId)
                    .eq(DailyCheckin::getCheckinDate, date)
                    .eq(DailyCheckin::getCheckinType, type)
            );
            if (count == 0) {
                sb.append("❌ 截图打卡：未完成\n");
                break;
            }
        }

        sb.append("\n今天加油补上吧！📚");

        return sb.toString();
    }

    /**
     * 记录通知已发送，防止重复
     */
    private void markNotified(Integer userId, String type, LocalDate date) {
        if (taskNotificationMapper.exists(userId, type, date)) return;
        TaskNotification tn = new TaskNotification();
        tn.setUserId(userId);
        tn.setNotificationType(type);
        tn.setNotificationDate(date);
        tn.setCreatedAt(LocalDateTime.now());
        taskNotificationMapper.insert(tn);
    }
}
