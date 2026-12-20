-- 任务系统 v2：每日任务三槽位，艾宾浩斯独立于每日任务

SET @add_task_definition_slot = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE task_definitions ADD COLUMN task_slot VARCHAR(20) DEFAULT NULL COMMENT ''每日任务槽位: mainline/practice/review''',
        'SELECT 1')
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'task_definitions'
      AND column_name = 'task_slot'
);
PREPARE stmt FROM @add_task_definition_slot;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @add_user_task_slot = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE user_tasks ADD COLUMN task_slot VARCHAR(20) DEFAULT NULL COMMENT ''每日任务槽位快照''',
        'SELECT 1')
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'user_tasks'
      AND column_name = 'task_slot'
);
PREPARE stmt FROM @add_user_task_slot;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 旧任务定义保留历史记录，但不再参与新每日任务生成。
UPDATE task_definitions
SET is_active = 0, task_slot = NULL
WHERE task_type IN (
    'practice', 'random_module', 'ai_chat',
    'poem_random_recite', 'poem_random_dictation',
    'knowledge_recite', 'knowledge_dictation',
    'knowledge_random_recite', 'knowledge_random_dictation',
    'weekly_exam'
);

UPDATE task_definitions
SET task_slot = 'mainline', is_active = 1, category = 1
WHERE task_type = 'challenge';

UPDATE task_definitions
SET task_slot = 'practice', is_active = 1, category = 1
WHERE task_type IN ('poem_dictation', 'poem_recite', 'math_calc', 'wrong_question');

UPDATE task_definitions
SET task_slot = 'review', is_active = 1, category = 1
WHERE task_type IN ('duration', 'accuracy', 'correct_count');

-- 旧的当日任务不删除，task_slot 为空时由新查询隐藏；历史记录保持不变。
