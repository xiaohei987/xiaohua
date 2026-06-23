-- ==========================================================
-- 为 exam_questions 增加 previous_line 字段（默写题上句提示）
-- ==========================================================

USE xiaohua_class;

ALTER TABLE exam_questions
ADD COLUMN previous_line VARCHAR(500) DEFAULT NULL
    COMMENT '上句提示（默写题用）';

CREATE INDEX idx_previous_line ON exam_questions(previous_line);
