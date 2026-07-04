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

        // 只检查学生（role=student），排除管理员和老师，避免把非学生用户算进未完成名单
        List<User> users = userMapper.selectList(
            new LambdaQueryWrapper<User>()
                .eq(User::getStatus, 1)
                .eq(User::getRole, "student")
        );

        if (users.isEmpty()) {
            log.info("没有需要检查的用户");
            return;
        }

        // 按通知人分组：完成 / 未完成分别收集，最后合并为一份日报发给每个通知人
        java.util.Map<String, java.util.List<String>> completedGroups = new java.util.LinkedHashMap<>();
        java.util.Map<String, java.util.List<String>> missedGroups = new java.util.LinkedHashMap<>();
        int missedCount = 0;
        int skippedNoNotifier = 0;

        for (User user : users) {
            try {
                boolean allDone = checkStudentCompletion(user, yesterday, weekStart);
                String name = user.getRealName() != null ? user.getRealName() : ("用户" + user.getId());
                String notifier = user.getWecomNotifier();
                boolean hasNotifier = notifier != null && !notifier.isBlank();

                if (allDone) {
                    if (hasNotifier) {
                        completedGroups.computeIfAbsent(notifier, k -> new java.util.ArrayList<>()).add(name);
                        log.debug("用户 {}（{}）前一天全部完成", name, user.getRole());
                    } else {
                        skippedNoNotifier++;
                        log.info("用户 {} 未设置通知人，跳过完成上报", name);
                    }
                } else {
                    missedCount++;
                    // 1) 私信提醒用户本人（绑定了 wecom_userid 才发）
                    String wecomUserid = user.getWecomUserid();
                    if (wecomUserid != null && !wecomUserid.isEmpty()) {
                        String reminder = buildReminderMessage(user, yesterday);
                        weComAppService.sendTextToUserAsync(reminder, wecomUserid);
                        log.debug("已私信提醒用户 {} ({})", name, wecomUserid);
                    } else {
                        log.info("用户 {} 未绑定 wecom_userid，跳过私信提醒", name);
                    }
                    // 2) 同时把未完成情况上报给该学生的通知人（合并进日报未完成名单）
                    if (hasNotifier) {
                        missedGroups.computeIfAbsent(notifier, k -> new java.util.ArrayList<>()).add(name);
                    } else {
                        skippedNoNotifier++;
                        log.info("用户 {} 未设置通知人，未完成情况不上报", name);
                    }
                }

                // 记录已发送
                markNotified(user.getId().intValue(), "daily_report", yesterday);

            } catch (Exception e) {
                log.warn("检查用户 {} 任务完成情况失败: {}", user.getId(), e.getMessage());
            }
        }

        // 合并发送：每个通知人一条日报（含其名下的完成 + 未完成名单）
        java.util.Set<String> notifiers = new java.util.LinkedHashSet<>();
        notifiers.addAll(completedGroups.keySet());
        notifiers.addAll(missedGroups.keySet());

        int totalCompleted = 0;
        int totalMissedReported = 0;
        for (String notifier : notifiers) {
            java.util.List<String> done = completedGroups.getOrDefault(notifier, java.util.Collections.emptyList());
            java.util.List<String> missed = missedGroups.getOrDefault(notifier, java.util.Collections.emptyList());
            totalCompleted += done.size();
            totalMissedReported += missed.size();

            String summary = buildSummaryMessage(done, missed, yesterday);
            weComAppService.sendTextToUserAsync(summary, notifier);
            log.debug("已发送日报给通知人 {}（完成 {} / 未完成 {}）", notifier, done.size(), missed.size());
        }

        log.info("每日报告完成：共 {} 名用户，{} 人完成，{} 人未完成（其中 {} 人已上报通知人），{} 人无通知人跳过（{} 个通知分组）",
            users.size(), totalCompleted, missedCount, totalMissedReported, skippedNoNotifier, notifiers.size());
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
     * 组装日报文案：同时列出该通知人名下「已完成」与「未完成」的学生名单。
     * 任一组的名单为空时，对应段落自动省略。
     */
    private String buildSummaryMessage(List<String> completedNames, List<String> missedNames, LocalDate date) {
        StringBuilder sb = new StringBuilder();
        sb.append("📊 昨日任务报告 — ").append(date).append("\n\n");

        if (!completedNames.isEmpty()) {
            sb.append("✅ 已完成（").append(completedNames.size()).append("人）：\n");
            for (int i = 0; i < completedNames.size(); i++) {
                sb.append("  ").append(i + 1).append(". ").append(completedNames.get(i)).append("\n");
            }
            sb.append("\n");
        }

        if (!missedNames.isEmpty()) {
            sb.append("❌ 未完成（").append(missedNames.size()).append("人）：\n");
            for (int i = 0; i < missedNames.size(); i++) {
                sb.append("  ").append(i + 1).append(". ").append(missedNames.get(i)).append("\n");
            }
            sb.append("\n");
        }

        // 兜底：理论上 notifier 至少有一组名单才会进入此方法
        if (completedNames.isEmpty() && missedNames.isEmpty()) {
            sb.append("（暂无数据）");
        } else if (missedNames.isEmpty()) {
            sb.append("💪 大家继续保持！");
        } else {
            sb.append("📚 未完成的同学今天记得补上！");
        }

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
