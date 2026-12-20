-- 任务系统 v5：将每日任务改为用户易理解的单步目标

UPDATE task_definitions
SET is_active = 0,
    task_slot = NULL
WHERE task_type IN (
    'challenge', 'poem_dictation', 'poem_recite', 'math_calc',
    'wrong_question', 'duration', 'correct_count', 'accuracy',
    'question_sprint', 'practice_variety'
);

INSERT INTO task_definitions
    (task_type, task_name, description, icon, category, task_slot, sort_order, is_active)
VALUES
    ('lesson_learning', '今日课文', '完成一次语文或数学课文练习', 'auto_stories', 1, 'mainline', 1, 1),
    ('special_practice', '今日专项', '完成一次指定专项练习', 'auto_awesome', 1, 'practice', 1, 1),
    ('mistake_replay', '错题回炉', '完成一次错题训练', 'restart_alt', 1, 'review', 1, 1),
    ('focus_session', '专注时段', '专心学习15分钟', 'timer', 1, 'review', 2, 1)
ON DUPLICATE KEY UPDATE
    task_name = VALUES(task_name),
    description = VALUES(description),
    icon = VALUES(icon),
    category = VALUES(category),
    task_slot = VALUES(task_slot),
    sort_order = VALUES(sort_order),
    is_active = VALUES(is_active);
