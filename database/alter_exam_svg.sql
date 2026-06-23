-- 为 exam_questions 表新增 svg_content 字段（地理读图分析题SVG图表）

ALTER TABLE exam_questions
ADD COLUMN IF NOT EXISTS svg_content TEXT DEFAULT NULL COMMENT 'SVG图表代码（地理读图分析题等）';
