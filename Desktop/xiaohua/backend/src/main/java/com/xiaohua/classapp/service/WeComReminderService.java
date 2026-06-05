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

        // 查询所有正常用户（包括管理员和老师，而不仅是学生）
        List<User> users = userMapper.selectList(
            new LambdaQueryWrapper<User>()
                .eq(User::getStatus, 1)
        );

        if (users.isEmpty()) {
            log.info("没有需要检查的用户");
            return;
        }

        // 按 wecomNotifier 分组收集完成的用户；null = 使用全局 touser
        java.util.Map<String, java.util.List<String>> notifierGroups = new java.util.LinkedHashMap<>();
        int missedCount = 0;

        for (User user : users) {
            try {
                boolean allDone = checkStudentCompletion(user, yesterday, weekStart);
                String name = user.getRealName() != null ? user.getRealName() : ("用户" + user.getId());
                if (allDone) {
                    String key = user.getWecomNotifier(); // null 表示发全局 touser
                    notifierGroups.computeIfAbsent(key, k -> new java.util.ArrayList<>()).add(name);
                    log.debug("用户 {}（{}）前一天全部完成", name, user.getRole());
                } else {
                    missedCount++;
                    // 私信提醒用户本人（每人一条，发给用户自己的 wecom_userid）
                    String reminder = buildReminderMessage(user, yesterday);
                    String wecomUserid = user.getWecomUserid();
                    if (wecomUserid != null && !wecomUserid.isEmpty()) {
                        weComAppService.sendTextToUserAsync(reminder, wecomUserid);
                        log.debug("已私信提醒用户 {} ({})", name, wecomUserid);
                    } else {
                        log.info("用户 {} 未绑定 wecom_userid，跳过私信提醒", name);
                    }
                }

                // 记录已发送
                markNotified(user.getId().intValue(), "daily_report", yesterday);

            } catch (Exception e) {
                log.warn("检查用户 {} 任务完成情况失败: {}", user.getId(), e.getMessage());
            }
        }

        // 按组分批发完成通知
        int totalCompleted = 0;
        for (java.util.Map.Entry<String, java.util.List<String>> entry : notifierGroups.entrySet()) {
            String notifier = entry.getKey();
            java.util.List<String> names = entry.getValue();
            totalCompleted += names.size();

            String summary = buildSummaryMessage(names, yesterday);
            if (notifier != null) {
                // 有指定通知人 → 发给该通知人
                weComAppService.sendTextToUserAsync(summary, notifier);
                log.debug("已发送完成报告给通知人 {}（{} 名用户）", notifier, names.size());
            } else {
                // 未指定通知人 → 发给全局 touser
                weComAppService.sendTextToAccountsAsync(summary);
                log.debug("已发送完成报告给全局 touser（{} 名用户）", names.size());
            }
            // 同时发给管理员通知接收人
            weComAppService.sendTextToAdminNotifiersAsync(summary);
        }

        log.info("每日报告完成：共 {} 名用户，{} 人完成，{} 人未完成（{} 个通知分组）",
            users.size(), totalCompleted, missedCount, notifierGroups.size());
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
     * 组装汇总通知文案（所有完成的学生合并为一条消息发送到 touser）
     */
    private String buildSummaryMessage(List<String> completedNames, LocalDate date) {
        StringBuilder sb = new StringBuilder();
        sb.append("🎉 昨日任务完成报告 — ").append(date).append("\n\n");
        sb.append("共有 ").append(completedNames.size()).append(" 名同学完成了昨天的全部任务：\n");
        for (int i = 0; i < completedNames.size(); i++) {
            sb.append("  ").append(i + 1).append(". ").append(completedNames.get(i)).append("\n");
        }
        sb.append("\n💪 大家继续保持！");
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
