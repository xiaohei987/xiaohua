-- 每日主线课程支持语文、数学、英语三科轮换；具体 subjectId 由后端按日期写入任务参数。
UPDATE task_definitions
SET task_name = '今日课程',
    description = '完成一次{subject}学习闯关'
WHERE task_type = 'lesson_learning';

UPDATE user_tasks
SET task_name = '今日课程',
    description = REPLACE(description, '课文练习', '学习闯关')
WHERE task_type = 'lesson_learning' AND status <> 2;
