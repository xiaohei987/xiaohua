-- ==========================================================
-- 小桦补习班 — 数据库建表脚本
-- 库：xiaohua_class    引擎：InnoDB    字符集：utf8mb4
-- 本期仅包含 users 表，后续业务表（exams、exam_questions 等）
-- 留待下一阶段再加。
--
-- 测试账号（admin / teacher1 / student1，密码均为 123456）
-- 由后端 Spring Boot 启动时自动初始化，本脚本不写入。
-- ==========================================================

CREATE DATABASE IF NOT EXISTS xiaohua_class
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE xiaohua_class;

CREATE TABLE IF NOT EXISTS users (
  id          INT          PRIMARY KEY AUTO_INCREMENT,
  username    VARCHAR(50)  UNIQUE                            COMMENT '用户名',
  password    VARCHAR(255) NOT NULL                          COMMENT 'BCrypt 加密后的密码',
  phone       VARCHAR(20)  UNIQUE                            COMMENT '手机号',
  real_name   VARCHAR(50)  DEFAULT NULL                      COMMENT '真实姓名',
  role        ENUM('student','teacher','admin') DEFAULT 'student' COMMENT '角色',
  avatar      VARCHAR(255) DEFAULT NULL                      COMMENT '头像 URL',
  grade       VARCHAR(20)  DEFAULT NULL                      COMMENT '年级',
  status      TINYINT      DEFAULT 1                         COMMENT '0-禁用 1-正常',
  created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ==========================================================
-- 学习闯关业务表
-- ==========================================================

CREATE TABLE IF NOT EXISTS textbooks (
  id           INT          PRIMARY KEY AUTO_INCREMENT,
  book_id      VARCHAR(20)  NOT NULL UNIQUE              COMMENT '业务ID：7a/7b',
  name         VARCHAR(50)  NOT NULL                     COMMENT '课本名称',
  grade_id     VARCHAR(10)  NOT NULL                     COMMENT '年级ID',
  subject_id   VARCHAR(20)  NOT NULL                     COMMENT '科目ID',
  publisher    VARCHAR(50)  DEFAULT NULL                 COMMENT '出版社',
  semester     VARCHAR(10)  DEFAULT NULL                 COMMENT '学期：上册/下册',
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_grade_subject (grade_id, subject_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课本表';

CREATE TABLE IF NOT EXISTS units (
  id           INT          PRIMARY KEY AUTO_INCREMENT,
  unit_id      VARCHAR(20)  NOT NULL                      COMMENT '业务ID：u1/u2...',
  UNIQUE KEY uk_book_unit (book_id, unit_id),
  book_id      VARCHAR(20)  NOT NULL                     COMMENT '所属课本ID',
  name         VARCHAR(100) NOT NULL                     COMMENT '单元名称',
  unit_order   INT          NOT NULL DEFAULT 1           COMMENT '排序',
  INDEX idx_book (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单元表';

CREATE TABLE IF NOT EXISTS lessons (
  id           INT          PRIMARY KEY AUTO_INCREMENT,
  lesson_id    VARCHAR(30)  NOT NULL UNIQUE              COMMENT '业务ID：7a-u1-1',
  title        VARCHAR(100) NOT NULL                     COMMENT '课文标题',
  author       VARCHAR(100) DEFAULT NULL                 COMMENT '作者',
  lesson_type  TINYINT      NOT NULL DEFAULT 1           COMMENT '1-现代文 2-古诗文 3-数学 4-历史 5-政治 6-生物 7-地理',
  unit_id      VARCHAR(20)  NOT NULL                     COMMENT '所属单元ID',
  book_id      VARCHAR(20)  NOT NULL                     COMMENT '所属课本ID',
  description  VARCHAR(500) DEFAULT NULL                 COMMENT '简介',
  content      MEDIUMTEXT     DEFAULT NULL                 COMMENT '课文正文',
  INDEX idx_unit (unit_id),
  INDEX idx_book (book_id),
  INDEX idx_unit_book (unit_id, book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课文表';

CREATE TABLE IF NOT EXISTS questions (
  id               INT          PRIMARY KEY AUTO_INCREMENT,
  question_id      VARCHAR(50)  NOT NULL UNIQUE          COMMENT '业务ID：7a-u1-1-q1',
  lesson_id        VARCHAR(30)  NOT NULL                 COMMENT '所属课文ID',
  question_type    TINYINT      NOT NULL DEFAULT 1       COMMENT '1-选择题 2-填空题 3-简答题 4-默写题 5-计算题 6-判断题',
  content          TEXT         NOT NULL                 COMMENT '题干',
  options          JSON         DEFAULT NULL             COMMENT '选项（选择题）',
  correct_answer   TEXT         NOT NULL                 COMMENT '正确答案',
  hint             VARCHAR(500) DEFAULT NULL             COMMENT '提示',
  score            INT          NOT NULL DEFAULT 10      COMMENT '分值',
  explanation      VARCHAR(1000) DEFAULT NULL            COMMENT '解析',
  previous_line    VARCHAR(500) DEFAULT NULL             COMMENT '上句（默写题）',
  next_line        VARCHAR(500) DEFAULT NULL             COMMENT '下句（默写题）',
  INDEX idx_lesson (lesson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目表';

-- ==========================================================
-- 数学计算专项练习表
-- ==========================================================

CREATE TABLE IF NOT EXISTS math_calc_problems (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    problem_id       VARCHAR(50)  NOT NULL UNIQUE              COMMENT '业务ID: mc-7a-001',
    grade_semester   VARCHAR(10)  NOT NULL                     COMMENT '年级学期: 7a/7b/8a/8b/9a/9b',
    problem_type     VARCHAR(20)  NOT NULL DEFAULT 'calculation' COMMENT '题目类型: calculation',
    content          TEXT         NOT NULL                     COMMENT '题面（支持 LaTeX）',
    figure           JSON         DEFAULT NULL                  COMMENT '几何图形描述 JSON',
    correct_answer   VARCHAR(500) NOT NULL                     COMMENT '正确答案',
    explanation      TEXT         DEFAULT NULL                  COMMENT '解析讲解',
    difficulty       TINYINT      DEFAULT 1                    COMMENT '难度 1-5',
    source           VARCHAR(100) DEFAULT NULL                  COMMENT '来源（教材页码）',
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_grade_semester (grade_semester)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数学计算题表';

-- ==========================================================
-- AI 老师 — 会话表
-- ==========================================================
CREATE TABLE IF NOT EXISTS chat_conversations (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    conversation_id  VARCHAR(36)  NOT NULL UNIQUE             COMMENT '会话UUID',
    user_id          INT          NOT NULL                    COMMENT '所属用户ID',
    title            VARCHAR(100) DEFAULT '新对话'             COMMENT '会话标题',
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI老师会话表';

-- ==========================================================
-- AI 老师 — 消息表
-- ==========================================================
CREATE TABLE IF NOT EXISTS chat_messages (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    message_id       VARCHAR(36)  NOT NULL UNIQUE             COMMENT '消息UUID',
    conversation_id  VARCHAR(36)  NOT NULL                    COMMENT '所属会话ID',
    role             ENUM('user','assistant') NOT NULL        COMMENT '消息角色',
    content          TEXT         NOT NULL                    COMMENT '消息内容',
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_conversation_id (conversation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI老师消息表';

-- ==========================================================
-- 考试试炼业务表
-- ==========================================================

-- 试卷/题库表
CREATE TABLE IF NOT EXISTS exam_papers (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    paper_id        VARCHAR(50)  NOT NULL UNIQUE          COMMENT '业务ID: exam-math-7b-mid-001',
    subject_id      VARCHAR(20)  NOT NULL                 COMMENT '学科: chinese/math/history/geography/politics/biology',
    grade_id        VARCHAR(10)  NOT NULL                 COMMENT '年级: 7/8/9',
    semester        VARCHAR(10)  NOT NULL                 COMMENT '学期: 上册/下册',
    paper_type      TINYINT      NOT NULL DEFAULT 1       COMMENT '1-试卷 2-题库',
    title           VARCHAR(200) NOT NULL                 COMMENT '试卷/题库标题',
    source_pdf      VARCHAR(255) NOT NULL                 COMMENT '来源PDF文件名',
    source_path     VARCHAR(500) DEFAULT NULL             COMMENT 'PDF原始路径',
    description     VARCHAR(500) DEFAULT NULL             COMMENT '描述',
    total_questions INT          DEFAULT 0                COMMENT '题目总数',
    total_score     INT          DEFAULT 100              COMMENT '总分',
    time_limit      INT          DEFAULT 60               COMMENT '时限(分钟), 0表示不限',
    difficulty      TINYINT      DEFAULT 2                COMMENT '难度 1-5',
    status          TINYINT      DEFAULT 1                COMMENT '0-禁用 1-启用',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_subject_grade (subject_id, grade_id),
    INDEX idx_paper_type (paper_type),
    INDEX idx_semester (semester)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷/题库表';

-- 题目表
CREATE TABLE IF NOT EXISTS exam_questions (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    question_id     VARCHAR(50)  NOT NULL UNIQUE          COMMENT '业务ID: exam-math-7b-mid-001-q01',
    paper_id        VARCHAR(50)  NOT NULL                 COMMENT '所属试卷ID',
    question_type   TINYINT      NOT NULL DEFAULT 1       COMMENT '1-选择题 2-填空题 3-简答题 4-判断题 5-计算题 6-材料题 7-连线题 8-综合题',
    question_order  INT          NOT NULL DEFAULT 1       COMMENT '题号顺序',
    content         TEXT         NOT NULL                 COMMENT '题干',
    options         JSON         DEFAULT NULL             COMMENT '选项（选择题）',
    correct_answer  TEXT         NOT NULL                 COMMENT '正确答案',
    explanation     TEXT         DEFAULT NULL             COMMENT '解析',
    score           INT          NOT NULL DEFAULT 1       COMMENT '分值',
    knowledge_point VARCHAR(200) DEFAULT NULL             COMMENT '知识点',
    has_image       TINYINT      DEFAULT 0                COMMENT '0-无图 1-有图',
    image_urls      JSON         DEFAULT NULL             COMMENT '图片URL列表',
    parent_id       VARCHAR(50)  DEFAULT NULL             COMMENT '父题ID(材料题/综合题的子题)',
    category        VARCHAR(20)  DEFAULT NULL             COMMENT '大题分类: jiyu/recitation/poem_appreciation/classical_reading/modern_reading/classic_literature',
    is_classified   TINYINT      NOT NULL DEFAULT 0       COMMENT '0-未分类 1-已自动分类 2-已人工确认',
    svg_content     TEXT         DEFAULT NULL             COMMENT 'SVG图表代码（地理读图分析题等）',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_paper (paper_id),
    INDEX idx_question_order (paper_id, question_order),
    INDEX idx_type (question_type),
    INDEX idx_category (category),
    INDEX idx_classified (is_classified)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试题目表';

-- 随机组卷实例表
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

-- 用户试卷作答记录表
CREATE TABLE IF NOT EXISTS exam_user_results (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    result_id       VARCHAR(36)  NOT NULL UNIQUE          COMMENT '作答记录UUID',
    user_id         INT          NOT NULL                 COMMENT '用户ID',
    paper_id        VARCHAR(50)  NOT NULL                 COMMENT '试卷ID',
    score           INT          DEFAULT 0                COMMENT '得分',
    total_score     INT          DEFAULT 0                COMMENT '总分',
    correct_count   INT          DEFAULT 0                COMMENT '正确题数',
    total_questions INT          DEFAULT 0                COMMENT '总题数',
    accuracy        DECIMAL(5,2) DEFAULT 0.00             COMMENT '正确率',
    time_spent      INT          DEFAULT 0                COMMENT '用时(秒)',
    status          TINYINT      NOT NULL DEFAULT 1       COMMENT '0-未完成 1-已完成',
    started_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    completed_at    TIMESTAMP    DEFAULT NULL,
    INDEX idx_user (user_id),
    INDEX idx_user_paper (user_id, paper_id),
    INDEX idx_completed (completed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户试卷作答记录表';

-- 用户题目作答明细表
CREATE TABLE IF NOT EXISTS exam_user_answers (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    result_id       VARCHAR(36)  NOT NULL                 COMMENT '所属作答记录ID',
    question_id     VARCHAR(50)  NOT NULL                 COMMENT '题目ID',
    user_answer     TEXT         DEFAULT NULL             COMMENT '用户答案',
    is_correct      TINYINT      DEFAULT 0                COMMENT '0-错误 1-正确',
    score           INT          DEFAULT 0                COMMENT '该题得分',
    answer_time     INT          DEFAULT 0                COMMENT '答题用时(秒)',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_result_question (result_id, question_id),
    INDEX idx_result (result_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户题目作答明细表';

-- 2025-05-17: AI 智能批改主观题 — 新增字段
ALTER TABLE exam_user_answers
ADD COLUMN ai_comment VARCHAR(500) NULL COMMENT 'AI 评语',
ADD COLUMN is_ai_graded TINYINT DEFAULT 0 COMMENT '是否 AI 批改（0=规则 1=AI）';

-- ==========================================================
-- 古诗表（用于考试试炼-古诗文默写模块）
-- ==========================================================
CREATE TABLE IF NOT EXISTS poems (
    id           INT          PRIMARY KEY AUTO_INCREMENT,
    poem_id      VARCHAR(32)  NOT NULL UNIQUE          COMMENT '业务ID: 7a-1/7b-1',
    title        VARCHAR(100) NOT NULL                 COMMENT '诗词标题',
    author       VARCHAR(50)  NOT NULL                 COMMENT '作者',
    dynasty      VARCHAR(20)  NOT NULL                 COMMENT '朝代',
    semester     VARCHAR(10)  NOT NULL                 COMMENT '学期: 上册/下册',
    content      TEXT         NOT NULL                 COMMENT '全文，句间用\\n分隔',
    grade_id     VARCHAR(10)  DEFAULT '7'              COMMENT '年级',
    INDEX idx_grade_semester (grade_id, semester)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='古诗表';

-- ==========================================================
-- AI联网搜卷 — 试卷来源表
-- ==========================================================
CREATE TABLE IF NOT EXISTS paper_sources (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    source_id       VARCHAR(50)  NOT NULL UNIQUE          COMMENT '来源业务ID: src-{uuid}',
    title           VARCHAR(200) NOT NULL                 COMMENT '试卷标题',
    url             VARCHAR(500) NOT NULL                 COMMENT '来源URL',
    website         VARCHAR(100) DEFAULT NULL             COMMENT '来源网站域名',
    subject_id      VARCHAR(20)  DEFAULT NULL             COMMENT '学科: chinese/math/english...',
    grade_id        VARCHAR(10)  DEFAULT NULL             COMMENT '年级: 7/8/9',
    semester        VARCHAR(10)  DEFAULT NULL             COMMENT '学期: 上册/下册',
    region          VARCHAR(50)  DEFAULT NULL             COMMENT '地区',
    year            VARCHAR(10)  DEFAULT NULL             COMMENT '年份',
    search_keyword  VARCHAR(200) DEFAULT NULL             COMMENT '搜索关键词',
    paper_id        VARCHAR(50)  DEFAULT NULL             COMMENT '关联的exam_papers.paper_id',
    status          TINYINT      DEFAULT 0                COMMENT '0-未导入 1-已导入',
    found_at        TIMESTAMP    DEFAULT CURRENT_TIMESTAMP COMMENT '发现时间',
    imported_at     TIMESTAMP    DEFAULT NULL             COMMENT '导入时间',
    INDEX idx_subject_grade (subject_id, grade_id),
    INDEX idx_status (status),
    INDEX idx_paper_id (paper_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='网络试卷来源表';

-- ==========================================================
-- 任务系统表
-- ==========================================================

CREATE TABLE IF NOT EXISTS task_definitions (
  id          INT          PRIMARY KEY AUTO_INCREMENT,
  task_type   VARCHAR(30)  NOT NULL UNIQUE              COMMENT '任务类型',
  task_name   VARCHAR(50)  NOT NULL                     COMMENT '任务名称',
  description VARCHAR(200) NOT NULL                     COMMENT '描述模板',
  icon        VARCHAR(50)  DEFAULT NULL                 COMMENT '图标标识',
  category    TINYINT      NOT NULL DEFAULT 1           COMMENT '1-每日 2-每周 3-限时',
  task_slot   VARCHAR(20)  DEFAULT NULL                 COMMENT '每日任务槽位: mainline/practice/review',
  sort_order  INT          NOT NULL DEFAULT 1           COMMENT '排序',
  is_active   TINYINT      NOT NULL DEFAULT 1           COMMENT '0-禁用 1-启用',
  created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务定义表';

CREATE TABLE IF NOT EXISTS user_tasks (
  id              INT          PRIMARY KEY AUTO_INCREMENT,
  task_id         VARCHAR(36)  NOT NULL UNIQUE          COMMENT '任务实例UUID',
  user_id         INT          NOT NULL                 COMMENT '用户ID',
  task_type       VARCHAR(30)  NOT NULL                 COMMENT '任务类型',
  task_name       VARCHAR(50)  NOT NULL                 COMMENT '任务名称快照',
  description     VARCHAR(200) NOT NULL                 COMMENT '任务描述快照',
  category        TINYINT      NOT NULL                 COMMENT '1-每日 2-每周',
  task_slot       VARCHAR(20)  DEFAULT NULL             COMMENT '每日任务槽位快照',
  params_json     JSON         DEFAULT NULL             COMMENT '任务参数',
  current_value   INT          NOT NULL DEFAULT 0       COMMENT '当前进度值',
  target_value    INT          NOT NULL DEFAULT 1       COMMENT '目标值',
  status          TINYINT      NOT NULL DEFAULT 0       COMMENT '0-未开始 1-进行中 2-已完成',
  task_date       DATE         NOT NULL                 COMMENT '任务所属日期',
  task_week_start DATE         DEFAULT NULL             COMMENT '周开始日期（每周任务）',
  created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  completed_at    TIMESTAMP    DEFAULT NULL             COMMENT '完成时间',
  INDEX idx_user_date (user_id, task_date),
  INDEX idx_user_week (user_id, task_week_start),
  INDEX idx_user_status (user_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户任务实例表';

CREATE TABLE IF NOT EXISTS task_events (
  id          INT          PRIMARY KEY AUTO_INCREMENT,
  user_id     INT          NOT NULL                   COMMENT '用户ID',
  event_type  VARCHAR(50)  NOT NULL                   COMMENT '事件类型',
  event_date  DATE         NOT NULL                   COMMENT '事件日期',
  value       INT          NOT NULL DEFAULT 1         COMMENT '事件数值',
  ref_type    VARCHAR(20)  DEFAULT NULL               COMMENT '关联类型',
  ref_id      VARCHAR(50)  DEFAULT NULL               COMMENT '关联ID',
  is_correct  TINYINT      DEFAULT NULL               COMMENT '0-错误 1-正确',
  accuracy    DECIMAL(5,2) DEFAULT NULL               COMMENT '正确率',
  created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_date_type (user_id, event_date, event_type),
  INDEX idx_user_date (user_id, event_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务进度事件表';

-- 任务定义初始化数据
INSERT INTO task_definitions (task_type, task_name, description, icon, category, task_slot, sort_order) VALUES
('weekly_exam', '每周试炼', '完成一次{subject}科目试炼', 'emoji_events', 2, NULL, 1),
('lesson_learning', '今日课文', '完成一次语文或数学课文练习', 'auto_stories', 1, 'mainline', 1),
('special_practice', '今日专项', '完成一次指定专项练习', 'auto_awesome', 1, 'practice', 1),
('mistake_replay', '错题回炉', '完成一次错题训练', 'restart_alt', 1, 'review', 1),
('focus_session', '专注时段', '累计专注学习达到15分钟', 'timer', 1, 'review', 2);

-- ==========================================================
-- 金币系统表（2025-05-19）
-- ==========================================================

-- users 表增加金币字段
ALTER TABLE users
ADD COLUMN coins INT NOT NULL DEFAULT 0 COMMENT '金币余额';

-- 金币交易记录表（审计与对账）
CREATE TABLE IF NOT EXISTS coin_transactions (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL                    COMMENT '用户ID',
    change_amount   INT          NOT NULL                    COMMENT '变动金额（正为增加，负为减少）',
    balance_after   INT          NOT NULL                    COMMENT '变动后余额',
    source_type     VARCHAR(30)  NOT NULL                    COMMENT '来源类型: challenge_first/practice/task_daily/task_weekly/store_purchase',
    source_id       VARCHAR(50)  DEFAULT NULL                COMMENT '来源业务ID（如课文ID、任务ID等）',
    description     VARCHAR(200) NOT NULL                    COMMENT '交易描述',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_created (user_id, created_at),
    INDEX idx_source (source_type, source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='金币交易流水表';

-- 用户课文首次完成记录表（防重复奖励）
CREATE TABLE IF NOT EXISTS user_lesson_completions (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL                    COMMENT '用户ID',
    lesson_id       VARCHAR(30)  NOT NULL                    COMMENT '课文ID',
    completed_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP   COMMENT '首次完成时间',
    UNIQUE KEY uk_user_lesson (user_id, lesson_id),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户课文首次完成记录表';

-- 每日练习金币领取记录表（每日上限控制）
CREATE TABLE IF NOT EXISTS user_practice_coin_records (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL                    COMMENT '用户ID',
    practice_type   VARCHAR(20)  NOT NULL                    COMMENT '练习类型: poem_dictation/math_calc',
    practice_date   DATE         NOT NULL                    COMMENT '练习日期',
    earned_coins    INT          NOT NULL DEFAULT 0          COMMENT '当日已领取金币数',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_practice_date (user_id, practice_type, practice_date),
    INDEX idx_user_date (user_id, practice_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='每日练习金币领取记录表';


CREATE TABLE IF NOT EXISTS coin_settings (
    id                INT          PRIMARY KEY AUTO_INCREMENT,
    setting_key       VARCHAR(50)  NOT NULL UNIQUE,
    setting_value     INT          NOT NULL DEFAULT 0,
    description       VARCHAR(200) NOT NULL,
    updated_at        TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='金币奖励配置表';

INSERT INTO coin_settings (setting_key, setting_value, description) VALUES
('task_weekly_reward', 10, '每周试炼完成奖励金币数'),
('challenge_first_reward', 5, '闯关首次完成奖励金币数'),
('practice_reward', 2, '练习达标每次奖励金币数'),
('practice_daily_limit', 10, '练习每日金币上限'),
('task_daily_reward', 2, '每日任务单项完成奖励金币数'),
('task_ebbinghaus_reward', 2, '艾宾浩斯任务完成奖励金币数'),
('exam_reward', 10, '考试试炼达标奖励金币数'),
('exam_accuracy_threshold', 60, '考试试炼达标正确率阈值(%)'),
('practice_accuracy_threshold', 60, '练习达标正确率阈值(%)'),
('wrong_training_reward', 5, '错题训练达标奖励金币数'),
('wrong_training_accuracy_threshold', 50, '错题训练达标正确率阈值(%)'),
('sentence_display_seconds', 60, '句子显示时长(秒)')
ON DUPLICATE KEY UPDATE setting_value = setting_value;

-- ==========================================================
-- 小银行系统表（2026-05-19）
-- ==========================================================

-- 用户银行存款账户表
CREATE TABLE IF NOT EXISTS user_bank_accounts (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL UNIQUE           COMMENT '用户ID',
    current_balance DECIMAL(18,4) NOT NULL DEFAULT 0.0000  COMMENT '活期存款本金',
    fixed_balance   DECIMAL(18,4) NOT NULL DEFAULT 0.0000  COMMENT '定期存款本金',
    current_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '活期余额最后更新时间（用于利息计算）',
    fixed_updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '定期余额最后更新时间（用于利息计算）',
    next_current_interest_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次活期结息时间',
    next_fixed_interest_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次定期结息时间',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户银行存款账户表';

-- 银行交易记录表
CREATE TABLE IF NOT EXISTS bank_transactions (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL                    COMMENT '用户ID',
    tx_type         VARCHAR(20)  NOT NULL                    COMMENT '交易类型: deposit/withdraw/transfer_out/interest_current/interest_fixed',
    account_type    VARCHAR(20)  NOT NULL                    COMMENT '账户类型: current/fixed',
    amount          DECIMAL(18,4) NOT NULL                   COMMENT '交易金额（正数）',
    fee             DECIMAL(18,4) NOT NULL DEFAULT 0.0000    COMMENT '手续费',
    interest_earned DECIMAL(18,4) NOT NULL DEFAULT 0.0000    COMMENT '结息金额（利息结算时）',
    balance_after   DECIMAL(18,4) NOT NULL                   COMMENT '该账户变动后余额',
    description     VARCHAR(200) NOT NULL                    COMMENT '交易描述',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_created (user_id, created_at),
    INDEX idx_type (tx_type, account_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='银行交易流水表';

-- ==========================================================
-- 错题训练系统表（2026-05-19）
-- ==========================================================

-- 错题本
CREATE TABLE IF NOT EXISTS wrong_questions (
    id              BIGINT       PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL,
    subject_id      VARCHAR(20)  NOT NULL COMMENT '学科: chinese/math/history/geography/politics/biology',
    source_type     VARCHAR(20)  NOT NULL COMMENT '来源: exam/poem/math_calc/math_quiz/math_quiz_image(图形题)',
    source_id       VARCHAR(64)  COMMENT '来源业务ID',
    question_content TEXT        COMMENT '题目内容快照',
    correct_answer  TEXT         COMMENT '正确答案',
    user_answer     TEXT         COMMENT '用户错误答案',
    knowledge_point VARCHAR(100) COMMENT '知识点',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_subject (user_id, subject_id),
    INDEX idx_user_source (user_id, source_type, source_id)
) COMMENT='错题本';

CREATE TABLE IF NOT EXISTS wrong_training_sessions (
    session_id      VARCHAR(64)  PRIMARY KEY,
    user_id         INT          NOT NULL,
    subject_id      VARCHAR(20)  NOT NULL,
    wrong_ids_json  TEXT         NOT NULL COMMENT '本次训练的错题ID列表(JSON数组)',
    status          TINYINT      DEFAULT 0 COMMENT '0-进行中 1-已完成',
    correct_count   INT          DEFAULT 0,
    total_count     INT          DEFAULT 0,
    accuracy        DECIMAL(5,2) DEFAULT 0.00,
    earned_coins    INT          DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    completed_at    TIMESTAMP    DEFAULT NULL,
    INDEX idx_user (user_id)
) COMMENT='错题训练会话';

CREATE TABLE IF NOT EXISTS wrong_training_answers (
    id              BIGINT       PRIMARY KEY AUTO_INCREMENT,
    session_id      VARCHAR(64)  NOT NULL,
    question_order  INT          NOT NULL,
    question_content TEXT        NOT NULL,
    question_type   INT          NOT NULL COMMENT '1-选择 2-填空 3-简答',
    options_json    TEXT         COMMENT '选项JSON',
    correct_answer  TEXT         NOT NULL,
    user_answer     TEXT         COMMENT '用户答案',
    is_correct      TINYINT      DEFAULT 0,
    score           INT          DEFAULT 0,
    ai_comment      VARCHAR(500) COMMENT 'AI评语',
    image_url       VARCHAR(255) COMMENT '图形题图片URL',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_session (session_id)
) COMMENT='错题训练作答明细';

-- ==========================================================
-- 知识点背诵模块表（2026-05-20）
-- ==========================================================

-- 知识点学科配置表
CREATE TABLE IF NOT EXISTS knowledge_subjects (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    subject_id      VARCHAR(20)  NOT NULL UNIQUE COMMENT '学科: history/geography/biology/politics/chinese/math/english',
    subject_name    VARCHAR(20)  NOT NULL COMMENT '显示名称',
    subject_color   VARCHAR(20)  DEFAULT NULL COMMENT '学科色值',
    is_available    TINYINT      NOT NULL DEFAULT 1 COMMENT '0-未开放 1-已开放',
    sort_order      INT          NOT NULL DEFAULT 1,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点学科配置表';

-- 知识点教材/复习资料表
CREATE TABLE IF NOT EXISTS knowledge_books (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    book_id         VARCHAR(30)  NOT NULL UNIQUE COMMENT '业务ID: history-7b',
    subject_id      VARCHAR(20)  NOT NULL COMMENT '学科ID',
    grade_id        VARCHAR(10)  NOT NULL COMMENT '年级: 7/8/9',
    semester        VARCHAR(10)  NOT NULL COMMENT '学期: 上册/下册',
    title           VARCHAR(100) NOT NULL COMMENT '资料标题',
    source_pdf      VARCHAR(255) DEFAULT NULL COMMENT '来源PDF文件名',
    total_points    INT          DEFAULT 0 COMMENT '知识点总数',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_subject_grade (subject_id, grade_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点复习资料表';

-- 知识点条目表
CREATE TABLE IF NOT EXISTS knowledge_points (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    point_id        VARCHAR(50)  NOT NULL UNIQUE COMMENT '业务ID: history-7b-1-1',
    book_id         VARCHAR(30)  NOT NULL COMMENT '所属资料ID',
    lesson_order    INT          NOT NULL DEFAULT 1 COMMENT '课序号',
    lesson_title    VARCHAR(100) NOT NULL COMMENT '课标题',
    point_order     INT          NOT NULL DEFAULT 1 COMMENT '知识点序号',
    title           VARCHAR(200) NOT NULL COMMENT '知识点标题',
    content         TEXT         NOT NULL COMMENT '知识点完整内容',
    keywords        JSON         NOT NULL COMMENT '提取的关键词列表',
    keyword_count   INT          NOT NULL DEFAULT 0 COMMENT '关键词总数',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_book (book_id),
    INDEX idx_lesson_order (book_id, lesson_order, point_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点条目表';

-- 用户知识点背诵记录表（防重复奖励）
CREATE TABLE IF NOT EXISTS knowledge_recite_records (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    user_id         INT          NOT NULL COMMENT '用户ID',
    point_id        VARCHAR(50)  NOT NULL COMMENT '知识点ID',
    mode            VARCHAR(20)  NOT NULL COMMENT '模式: select/random',
    accuracy        DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '正确率',
    matched_keywords INT         NOT NULL DEFAULT 0 COMMENT '匹配关键词数',
    total_keywords  INT          NOT NULL DEFAULT 0 COMMENT '总关键词数',
    earned_coins    INT          NOT NULL DEFAULT 0 COMMENT '获得金币',
    user_speech     TEXT         DEFAULT NULL COMMENT '用户语音原文',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_point_mode (user_id, point_id, mode),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户知识点背诵记录表';

-- 知识点背诵金币配置
INSERT INTO coin_settings (setting_key, setting_value, description) VALUES
('recite_select_reward', 5, '知识点背诵-选择背诵成功奖励金币'),
('recite_random_reward', 2, '知识点背诵-随机背诵成功奖励金币'),
('recite_accuracy_threshold', 80, '知识点背诵达标正确率阈值(%)')
ON DUPLICATE KEY UPDATE setting_value = setting_value;

-- 初始化学科数据
INSERT INTO knowledge_subjects (subject_id, subject_name, is_available, sort_order) VALUES
('history', '历史', 1, 1),
('geography', '地理', 1, 2),
('biology', '生物', 1, 3),
('politics', '政治', 1, 4),
('chinese', '语文', 0, 5),
('math', '数学', 0, 6),
('english', '英语', 0, 7)
ON DUPLICATE KEY UPDATE subject_name = subject_name;

-- ==========================================================
-- APP 版本管理表（应用内更新）
-- ==========================================================
CREATE TABLE IF NOT EXISTS app_versions (
    id              INT          PRIMARY KEY AUTO_INCREMENT,
    version_code    INT          NOT NULL COMMENT '版本号（数字，用于比较）',
    version_name    VARCHAR(20)  NOT NULL COMMENT '版本名（展示用，如 1.0.1）',
    download_url    VARCHAR(500) NOT NULL COMMENT 'APK 下载地址',
    changelog       TEXT         DEFAULT NULL COMMENT '更新日志',
    force_update    TINYINT      DEFAULT 0 COMMENT '是否强制更新 0-否 1-是',
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='APP版本管理表';

INSERT INTO app_versions (version_code, version_name, download_url, changelog, force_update) VALUES
(1, '1.0.0', 'http://your-server-ip/download/app-release.apk', '首个正式版本', 0);

-- ==========================================================
-- 应用配置表（银行利率等全局配置）
-- ==========================================================
CREATE TABLE IF NOT EXISTS app_settings (
    id           INT          PRIMARY KEY AUTO_INCREMENT,
    setting_key  VARCHAR(100) NOT NULL UNIQUE COMMENT '配置键',
    setting_value VARCHAR(500) NOT NULL COMMENT '配置值',
    description  VARCHAR(255) DEFAULT NULL COMMENT '配置说明',
    updated_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='应用配置表';

INSERT INTO app_settings (setting_key, setting_value, description) VALUES
('bank_current_weekly_rate', '0.001', '银行活期周利率'),
('bank_fixed_weekly_rate', '0.01', '银行定期周利率')
ON DUPLICATE KEY UPDATE setting_value = setting_value;

-- ==========================================================
-- 用户道具表（商店）
-- ==========================================================
CREATE TABLE IF NOT EXISTS user_items (
    id           INT          PRIMARY KEY AUTO_INCREMENT,
    user_id      INT          NOT NULL COMMENT '用户ID',
    item_id      VARCHAR(50)  NOT NULL COMMENT '道具ID',
    quantity     INT          NOT NULL DEFAULT 0 COMMENT '数量',
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_item (user_id, item_id),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户道具表';

-- 补充古诗金币配置
INSERT IGNORE INTO coin_settings (setting_key, setting_value, description) VALUES
('poem_recite_accuracy_threshold', 60, '古诗背诵达标正确率阈值(%)'),
('poem_dictation_accuracy_threshold', 60, '古诗默写达标正确率阈值(%)');

-- 补充数学计算正确率阈值配置
INSERT IGNORE INTO coin_settings (setting_key, setting_value, description) VALUES
('math_calc_accuracy_threshold', 60, '数学计算达标正确率阈值(%)');

-- 针对练习·数学计算各年级默认开放配置（1=默认开放，0=按学习闯关进度解锁）
INSERT IGNORE INTO coin_settings (setting_key, setting_value, description) VALUES
('math_calc_grade_7_default_open', 1, '数学计算七年级默认开放(1=开,0=按闯关解锁)'),
('math_calc_grade_8_default_open', 0, '数学计算八年级默认开放(1=开,0=按闯关解锁)'),
('math_calc_grade_9_default_open', 0, '数学计算九年级默认开放(1=开,0=按闯关解锁)');

-- ==========================================================
-- 用户激活效果表（双倍金币卡等，2026-05-28）
-- ==========================================================

CREATE TABLE IF NOT EXISTS user_active_effects (
    id           INT          PRIMARY KEY AUTO_INCREMENT,
    user_id      INT          NOT NULL COMMENT '用户ID',
    effect_type  VARCHAR(50)  NOT NULL COMMENT '效果类型: double_coins',
    started_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '激活时间',
    expires_at   TIMESTAMP    NOT NULL COMMENT '过期时间',
    is_active    TINYINT      NOT NULL DEFAULT 1 COMMENT '0-已过期 1-生效中',
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_active (user_id, is_active),
    INDEX idx_expires (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户激活效果表';

-- 商店配置（双倍金币卡价格和时长）
INSERT INTO app_settings (setting_key, setting_value, description) VALUES
('store_double_coins_price', '50', '双倍金币卡价格（金币）'),
('store_double_coins_duration_minutes', '60', '双倍金币卡有效时长（分钟）')
ON DUPLICATE KEY UPDATE setting_value = setting_value;

-- 商店配置（提示道具包价格和数量）
INSERT INTO app_settings (setting_key, setting_value, description) VALUES
('store_hint_pack_price', '20', '提示道具包价格（金币）'),
('store_hint_pack_quantity', '5', '提示道具包每次购买数量')
ON DUPLICATE KEY UPDATE setting_value = setting_value;

-- 2026-06-24 银行利息发放改造：增加下次结息时间字段
ALTER TABLE user_bank_accounts
    ADD COLUMN IF NOT EXISTS next_current_interest_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次活期结息时间',
    ADD COLUMN IF NOT EXISTS next_fixed_interest_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次定期结息时间';

-- ==========================================================
-- 四科闯关防作弊
-- ==========================================================
CREATE TABLE IF NOT EXISTS anti_cheat_sessions (
    session_id       VARCHAR(36) PRIMARY KEY,
    user_id          BIGINT NOT NULL,
    subject          VARCHAR(20) NOT NULL,
    point_id         BIGINT NOT NULL,
    max_violations   INT NOT NULL DEFAULT 3,
    violation_count  INT NOT NULL DEFAULT 0,
    status            VARCHAR(16) NOT NULL DEFAULT 'active',
    started_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at      DATETIME NULL,
    expires_at        DATETIME NOT NULL,
    INDEX idx_anti_cheat_user_status (user_id, status),
    INDEX idx_anti_cheat_expire (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='四科闯关防作弊会话';

CREATE TABLE IF NOT EXISTS anti_cheat_events (
    id                  BIGINT PRIMARY KEY AUTO_INCREMENT,
    event_id            VARCHAR(36) NOT NULL UNIQUE,
    session_id          VARCHAR(36) NOT NULL,
    user_id             BIGINT NOT NULL,
    event_type          VARCHAR(32) NOT NULL,
    client_occurred_at  DATETIME NULL,
    received_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    violation_number    INT NOT NULL,
    action_taken        VARCHAR(16) NOT NULL,
    proctor_snapshot    VARCHAR(1000) NULL,
    notification_status VARCHAR(16) NOT NULL DEFAULT 'pending',
    INDEX idx_anti_cheat_event_session (session_id),
    INDEX idx_anti_cheat_event_user_time (user_id, received_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='防作弊违规审计事件';

CREATE TABLE IF NOT EXISTS anti_cheat_proctors (
    id                       BIGINT PRIMARY KEY AUTO_INCREMENT,
    student_user_id          BIGINT NOT NULL,
    proctor_wecom_userid     VARCHAR(128) NOT NULL,
    created_by               BIGINT NULL,
    created_at               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_anti_cheat_student_proctor (student_user_id, proctor_wecom_userid),
    INDEX idx_anti_cheat_proctor_student (student_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生防作弊监考人绑定';

CREATE TABLE IF NOT EXISTS anti_cheat_speech_results (
    speech_result_id VARCHAR(36) PRIMARY KEY,
    session_id       VARCHAR(36) NOT NULL,
    user_id          BIGINT NOT NULL,
    transcript       MEDIUMTEXT NOT NULL,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_anti_cheat_speech_session (session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受保护语音识别结果';

INSERT INTO app_settings (setting_key, setting_value, description) VALUES
('anti_cheat_max_violations', '3', '四科闯关防作弊终止次数（1-10）')
ON DUPLICATE KEY UPDATE setting_value = setting_value;
