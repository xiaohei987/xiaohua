-- 修复 task_events.event_type 列长度不足的问题
-- "wrong_question_training_complete" 有 32 个字符，原 VARCHAR(20) 会截断导致任务进度上报失败
ALTER TABLE task_events MODIFY COLUMN event_type VARCHAR(50) NOT NULL COMMENT '事件类型';
