-- 任务奖励 v4：每日任务与艾宾浩斯任务默认奖励改为 2 金币

INSERT INTO coin_settings (setting_key, setting_value, description)
VALUES ('task_daily_reward', 2, '每日任务单项完成奖励金币数')
ON DUPLICATE KEY UPDATE setting_value = 2;

INSERT INTO coin_settings (setting_key, setting_value, description)
VALUES ('task_ebbinghaus_reward', 2, '艾宾浩斯任务完成奖励金币数')
ON DUPLICATE KEY UPDATE setting_value = 2;
