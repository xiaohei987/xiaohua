-- 任务系统 v4：替换旧每日任务，保留历史任务实例

UPDATE task_definitions
SET is_active = 0,
    task_slot = NULL
WHERE category = 1
  AND task_type IN (
    'challenge', 'poem_dictation', 'poem_recite', 'math_calc',
    'wrong_question', 'duration', 'correct_count', 'accuracy'
  );

INSERT INTO task_definitions
    (task_type, task_name, description, icon, category, task_slot, sort_order, is_active)
VALUES
    ('lesson_learning', '今日课文', '完成一次非艾宾浩斯课文学习或测验', 'auto_stories', 1, 'mainline', 1, 1),
    ('question_sprint', '答题冲刺', '当天累计答对5道题目', 'bolt', 1, 'practice', 1, 1),
    ('practice_variety', '多样练习', '当天完成两种不同学习模块', 'hub', 1, 'practice', 2, 1),
    ('mistake_replay', '错题回炉', '完成一次错题训练', 'restart_alt', 1, 'review', 1, 1),
    ('focus_session', '专注时段', '累计专注学习达到15分钟', 'timer', 1, 'review', 2, 1)
ON DUPLICATE KEY UPDATE
    task_name = VALUES(task_name),
    description = VALUES(description),
    icon = VALUES(icon),
    category = VALUES(category),
    task_slot = VALUES(task_slot),
    sort_order = VALUES(sort_order),
    is_active = VALUES(is_active);
