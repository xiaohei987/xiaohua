-- ==========================================================
-- 语文常规试卷练习模块 — 数据库变更脚本
-- 为 exam_questions 增加大题分类字段
-- 新增 exam_random_papers 随机组卷实例表
-- ==========================================================

USE xiaohua_class;

-- 1. 给 exam_questions 增加分类字段
ALTER TABLE exam_questions
ADD COLUMN category VARCHAR(20) DEFAULT NULL
    COMMENT '大题分类: jiyu积累运用 reading1现代文一 reading2现代文二 poetry古诗 classical文言文',
ADD COLUMN is_classified TINYINT NOT NULL DEFAULT 0
    COMMENT '0-未分类 1-已自动分类 2-已人工确认';

-- 2. 新增索引
CREATE INDEX idx_category ON exam_questions(category);
CREATE INDEX idx_classified ON exam_questions(is_classified);

-- 3. 新增随机试卷实例表
CREATE TABLE IF NOT EXISTS exam_random_papers (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    random_paper_id VARCHAR(50)  NOT NULL UNIQUE          COMMENT '随机试卷ID: rand-{uuid}',
    user_id         INT          NOT NULL                 COMMENT '生成用户ID',
    subject_id      VARCHAR(20)  NOT NULL                 COMMENT '学科',
    grade_id        VARCHAR(10)  NOT NULL                 COMMENT '年级',
    semester        VARCHAR(10)  NOT NULL                 COMMENT '学期: 上册/下册',
    title           VARCHAR(200) NOT NULL                 COMMENT '试卷标题',
    total_questions INT          DEFAULT 0                COMMENT '题目总数',
    total_score     INT          DEFAULT 0                COMMENT '总分',
    sections_json   JSON         NOT NULL                 COMMENT '大题配置: [{category, name, questions:[], score}]',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    expires_at      TIMESTAMP    DEFAULT NULL             COMMENT '过期时间(7天后)',
    INDEX idx_user (user_id),
    INDEX idx_expires (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='随机组卷实例表';
