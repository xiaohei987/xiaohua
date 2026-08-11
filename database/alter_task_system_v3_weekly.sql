-- 任务系统 v3：恢复独立每周试炼

UPDATE task_definitions
SET task_name = '每周试炼',
    description = '完成一次{subject}科目试炼',
    icon = 'emoji_events',
    category = 2,
    task_slot = NULL,
    sort_order = 1,
    is_active = 1
WHERE task_type = 'weekly_exam';

INSERT INTO task_definitions
    (task_type, task_name, description, icon, category, task_slot, sort_order, is_active)
SELECT 'weekly_exam', '每周试炼', '完成一次{subject}科目试炼', 'emoji_events', 2, NULL, 1, 1
WHERE NOT EXISTS (
    SELECT 1 FROM task_definitions WHERE task_type = 'weekly_exam'
);

INSERT INTO coin_settings (setting_key, setting_value, description)
VALUES ('task_weekly_reward', 10, '每周试炼完成奖励金币数')
ON DUPLICATE KEY UPDATE setting_value = setting_value;
