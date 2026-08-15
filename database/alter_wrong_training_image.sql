-- 错题训练支持图形题：作答明细增加图片URL字段（2026-08-15）
ALTER TABLE wrong_training_answers
    ADD COLUMN image_url VARCHAR(255) COMMENT '图形题图片URL' AFTER ai_comment;
