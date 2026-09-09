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

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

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

    /** 打卡类型 → 消息中的展示名称（LinkedHashMap 保证顺序稳定） */
    private static final java.util.LinkedHashMap<String, String> CHECKIN_LABELS = new java.util.LinkedHashMap<>() {{
        put("duolingo", "多邻国打卡");
        put("beiwords", "背单词打卡");
    }};

    /** 消息分隔线（全角横线，企微客户端下对齐效果稳定） */
    private static final String SEPARATOR = "━━━━━━━━━━━━━━━━";

    private static final String[] WEEKDAYS = {"周一", "周二", "周三", "周四", "周五", "周六", "周日"};

    @Scheduled(cron = "0 0 0 * * ?")
    public void dailyReport() {
        log.info("开始执行每日任务完成情况检查...");
        LocalDate yesterday = LocalDate.now().minusDays(1);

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
        java.util.Map<String, java.util.List<CompletedStudent>> completedGroups = new java.util.LinkedHashMap<>();
        java.util.Map<String, java.util.List<MissedStudent>> missedGroups = new java.util.LinkedHashMap<>();
        int missedCount = 0;
        int skippedNoNotifier = 0;

        for (User user : users) {
            try {
                TaskBreakdown breakdown = collectBreakdown(user, yesterday);
                String name = user.getRealName() != null ? user.getRealName() : ("用户" + user.getId());
                String notifier = user.getWecomNotifier();
                boolean hasNotifier = notifier != null && !notifier.isBlank();

                if (breakdown.allDone()) {
                    if (hasNotifier) {
                        completedGroups.computeIfAbsent(notifier, k -> new java.util.ArrayList<>())
                            .add(new CompletedStudent(name, breakdown.completed()));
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
                        String reminder = buildReminderMessage(name, breakdown, yesterday);
                        weComAppService.sendTextToUserAsync(reminder, wecomUserid);
                        log.debug("已私信提醒用户 {} ({})", name, wecomUserid);
                    } else {
                        log.info("用户 {} 未绑定 wecom_userid，跳过私信提醒", name);
                    }
                    // 2) 同时把未完成情况上报给该学生的通知人（合并进日报未完成名单，附具体任务明细）
                    if (hasNotifier) {
                        missedGroups.computeIfAbsent(notifier, k -> new java.util.ArrayList<>())
                            .add(new MissedStudent(name, breakdown.missed()));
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
            java.util.List<CompletedStudent> done = completedGroups.getOrDefault(notifier, java.util.Collections.emptyList());
            java.util.List<MissedStudent> missed = missedGroups.getOrDefault(notifier, java.util.Collections.emptyList());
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
     * 收集单个学生当天的任务完成明细：completed / missed 两个列表。
     * 只统计实际拥有的任务类型（每日任务 targetValue>0、两项截图打卡、艾宾浩斯复习）。
     */
    private TaskBreakdown collectBreakdown(User student, LocalDate date) {
        Integer userId = student.getId().intValue();
        java.util.List<String> completed = new java.util.ArrayList<>();
        java.util.List<String> missed = new java.util.ArrayList<>();

        List<UserTask> dailyTasks = userTaskMapper.selectCurrentDailyTasks(userId, date);
        List<UserTask> availableTasks = dailyTasks.stream()
            .filter(task -> task.getTargetValue() != null && task.getTargetValue() > 0)
            .toList();
        for (UserTask task : availableTasks) {
            String label = task.getTaskName() != null && !task.getTaskName().isBlank()
                ? task.getTaskName() : task.getTaskType();
            if (task.getStatus() != null && task.getStatus() == 2) {
                completed.add(label);
            } else {
                int current = task.getCurrentValue() != null ? task.getCurrentValue() : 0;
                missed.add(label + "（" + current + "/" + task.getTargetValue() + "）");
            }
        }

        // 检查截图打卡（逐项区分多邻国 / 背单词）
        for (java.util.Map.Entry<String, String> entry : CHECKIN_LABELS.entrySet()) {
            long count = dailyCheckinMapper.selectCount(
                new LambdaQueryWrapper<DailyCheckin>()
                    .eq(DailyCheckin::getUserId, userId)
                    .eq(DailyCheckin::getCheckinDate, date)
                    .eq(DailyCheckin::getCheckinType, entry.getKey())
            );
            (count > 0 ? completed : missed).add(entry.getValue());
        }

        // 实时完成检查会在艾宾浩斯完成时记录 completion，按日期读取该记录，避免零点后误查到今天的数据
        boolean ebbinghausDone = taskNotificationMapper.exists(userId, "completion", date);
        (ebbinghausDone ? completed : missed).add("艾宾浩斯复习");

        return new TaskBreakdown(completed, missed);
    }

    /** 单个学生当天的任务完成明细 */
    private record TaskBreakdown(java.util.List<String> completed, java.util.List<String> missed) {
        boolean allDone() {
            return missed.isEmpty();
        }
    }

    /** 已完成学生（供日报排版：姓名 + 当天完成任务明细分开渲染） */
    private record CompletedStudent(String name, java.util.List<String> completedTasks) {
    }

    /** 未完成学生（供日报排版：姓名 + 未完成任务明细分开渲染） */
    private record MissedStudent(String name, java.util.List<String> missedTasks) {
    }

    /**
     * 组装日报文案：同时列出该通知人名下「已完成」与「未完成」的学生名单，
     * 已完成的学生逐项列出当天完成的任务，未完成的学生逐项缩进列出未完成任务明细，
     * 头部附日期与完成率。任一组的名单为空时，对应段落自动省略。
     */
    private String buildSummaryMessage(List<CompletedStudent> completedStudents, List<MissedStudent> missedNames, LocalDate date) {
        StringBuilder sb = new StringBuilder();
        sb.append("📊 每日任务报告\n");
        sb.append("📅 ").append(date).append("（").append(WEEKDAYS[date.getDayOfWeek().getValue() - 1]).append("）\n");
        int total = completedStudents.size() + missedNames.size();
        if (total > 0) {
            sb.append("🎯 完成率 ").append(Math.round(completedStudents.size() * 100.0 / total))
              .append("%（").append(completedStudents.size()).append("/").append(total).append("）\n");
        }
        sb.append(SEPARATOR).append("\n\n");

        if (!completedStudents.isEmpty()) {
            sb.append("✅ 已完成 · ").append(completedStudents.size()).append("人\n");
            for (int i = 0; i < completedStudents.size(); i++) {
                CompletedStudent student = completedStudents.get(i);
                sb.append("  ").append(i + 1).append(". ").append(student.name()).append("\n");
                for (String task : student.completedTasks()) {
                    sb.append("     ✔ ").append(task).append("\n");
                }
            }
            sb.append("\n");
        }

        if (!missedNames.isEmpty()) {
            sb.append("❌ 未完成 · ").append(missedNames.size()).append("人\n");
            for (int i = 0; i < missedNames.size(); i++) {
                MissedStudent student = missedNames.get(i);
                sb.append("  ").append(i + 1).append(". ").append(student.name()).append("\n");
                for (String task : student.missedTasks()) {
                    sb.append("     ✘ ").append(task).append("\n");
                }
            }
            sb.append("\n");
        }

        // 兜底：理论上 notifier 至少有一组名单才会进入此方法
        if (completedStudents.isEmpty() && missedNames.isEmpty()) {
            sb.append("（暂无数据）");
        } else if (missedNames.isEmpty()) {
            sb.append("🎉 全员完成，继续保持！");
        } else {
            sb.append("📚 未完成的同学今天记得补上！");
        }

        return sb.toString();
    }

    /**
     * 组装未完成提醒文案（私信给学生本人），逐项列出已完成与未完成的任务
     */
    private String buildReminderMessage(String name, TaskBreakdown breakdown, LocalDate date) {
        StringBuilder sb = new StringBuilder();
        sb.append("⚠️ 昨日任务提醒\n");
        sb.append("📅 ").append(date).append("（").append(WEEKDAYS[date.getDayOfWeek().getValue() - 1]).append("）\n");
        sb.append(SEPARATOR).append("\n\n");

        sb.append(name).append("同学，你昨天还有 ").append(breakdown.missed().size()).append(" 项任务未完成：\n\n");

        if (!breakdown.completed().isEmpty()) {
            sb.append("✅ 已完成 · ").append(breakdown.completed().size()).append("项\n");
            for (String item : breakdown.completed()) {
                sb.append("  ✔ ").append(item).append("\n");
            }
            sb.append("\n");
        }

        sb.append("❌ 未完成 · ").append(breakdown.missed().size()).append("项\n");
        for (String item : breakdown.missed()) {
            sb.append("  ✘ ").append(item).append("\n");
        }

        sb.append("\n💪 今天记得补上，加油哦！");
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
