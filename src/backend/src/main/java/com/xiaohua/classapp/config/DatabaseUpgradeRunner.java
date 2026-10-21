package com.xiaohua.classapp.config;

import com.xiaohua.classapp.service.ReciteSchedule;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.nio.charset.StandardCharsets;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 数据库自动升级：启动时检查并添加缺失的字段
 */
@Slf4j
@Component
public class DatabaseUpgradeRunner implements CommandLineRunner {

    private final JdbcTemplate jdbcTemplate;
    private final TransactionTemplate transactionTemplate;

    public DatabaseUpgradeRunner(JdbcTemplate jdbcTemplate, TransactionTemplate transactionTemplate) {
        this.jdbcTemplate = jdbcTemplate;
        this.transactionTemplate = transactionTemplate;
    }

    @Override
    public void run(String... args) {
        try {
            upgradeExamUserAnswers();
            upgradeUserLessonCompletions();
            createPoemProgressTable();
            createDailyCheckinsTable();
            upgradeDailyCheckinsAddType();
            seedCheckinRewardSetting();
            seedCoinSetting("task_ebbinghaus_reward", 2, "艾宾浩斯任务完成奖励金币数");
            createWeComSettingsTable();
            createAiSettingsTable();
            upgradeUserBankAccounts();
            upgradeTaskEventsEventType();
            upgradeMathVideoTables();
            upgradeMathVideoGrade();
            upgradeMathVideoSubtitle();
            createMathVideoImageCacheTable();
            createExamQuestionImageCacheTable();
            upgradeExamQuestionsCategoryIndex();
            createBiologyFigureLibraryTable();
            createChineseVideoTable();
            createEnglishVideoTable();
            seedEnglishVideos();
            createHistoryReciteTables();
            seedRecitePointsIfEmpty("history_recite_points", "db/seed/history_recite_points_seed.sql");
            upgradeHistoryReciteFirstLearnDateNullable();
            createPoliticsReciteTables();
            seedRecitePointsIfEmpty("politics_recite_points", "db/seed/politics_recite_points_seed.sql");
            createBiologyReciteTables();
            seedRecitePointsIfEmpty("biology_recite_points", "db/seed/biology_recite_points_seed.sql");
            createGeographyReciteTables();
            seedRecitePointsIfEmpty("geography_recite_points", "db/seed/geography_recite_points_seed.sql");
            fixRecitePointBlankData();
            reconcileRecitePointsWithSeed();
            migrateKnowledgeReciteSettings();
            seedReciteIntervalSettings();
            createAntiCheatTables();
            seedAppSetting("anti_cheat_max_violations", "3", "四科闯关防作弊终止次数（1-10）");
            upgradeChatConversationsAddLanguage();
            upgradeTaskSystemV2();
            syncMainlineCourseTaskText();
            seedCoinSetting("task_daily_reward", 2, "每日任务单项完成奖励金币数");
            seedCoinSetting("task_weekly_reward", 10, "每周试炼完成奖励金币数");
            createWithdrawTables();
            createPaymentMonitorTables();
            createLoanTables();
            seedLoanSettings();
        } catch (Exception e) {
            log.error("数据库自动升级失败", e);
        }
    }

    private void upgradeExamUserAnswers() {
        boolean hasAiComment = columnExists("exam_user_answers", "ai_comment");
        boolean hasIsAiGraded = columnExists("exam_user_answers", "is_ai_graded");

        if (!hasAiComment) {
            jdbcTemplate.execute("ALTER TABLE exam_user_answers ADD COLUMN ai_comment VARCHAR(500) NULL COMMENT 'AI 评语'");
            log.info("数据库升级：exam_user_answers 表新增 ai_comment 字段");
        }

        if (!hasIsAiGraded) {
            jdbcTemplate.execute("ALTER TABLE exam_user_answers ADD COLUMN is_ai_graded TINYINT DEFAULT 0 COMMENT '是否 AI 批改（0=规则 1=AI）'");
            log.info("数据库升级：exam_user_answers 表新增 is_ai_graded 字段");
        }

        if (hasAiComment && hasIsAiGraded) {
            log.debug("数据库检查通过：exam_user_answers 表字段已就绪");
        }
    }

    private boolean columnExists(String tableName, String columnName) {
        try {
            String sql = "SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?";
            jdbcTemplate.queryForObject(sql, Integer.class, tableName, columnName);
            return true;
        } catch (EmptyResultDataAccessException e) {
            return false;
        }
    }

    /** 出题查重高频执行 WHERE category=? AND paper_id LIKE 'ai-%-bank' ORDER BY id DESC，加(category,id)索引避免全表扫描 */
    private void upgradeExamQuestionsCategoryIndex() {
        if (!indexExists("exam_questions", "idx_exam_questions_category")) {
            jdbcTemplate.execute("ALTER TABLE exam_questions ADD INDEX idx_exam_questions_category (category, id)");
            log.info("数据库升级：exam_questions 表新增 (category,id) 索引");
        }
    }

    private boolean indexExists(String tableName, String indexName) {
        // 复合索引在 STATISTICS 中每列占一行（N 列索引返回 N 行），
        // queryForObject 遇多行会抛 IncorrectResultSizeDataAccessException，
        // 导致 run() 外层 catch 吞掉异常、跳过其后全部升级步骤
        String sql = "SELECT 1 FROM information_schema.STATISTICS"
                + " WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND INDEX_NAME = ? LIMIT 1";
        return !jdbcTemplate.queryForList(sql, Integer.class, tableName, indexName).isEmpty();
    }

    private void upgradeUserBankAccounts() {
        if (!columnExists("user_bank_accounts", "next_current_interest_at")) {
            jdbcTemplate.execute("ALTER TABLE user_bank_accounts ADD COLUMN next_current_interest_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次活期结息时间'");
            log.info("数据库升级：user_bank_accounts 表新增 next_current_interest_at 字段");
        }
        if (!columnExists("user_bank_accounts", "next_fixed_interest_at")) {
            jdbcTemplate.execute("ALTER TABLE user_bank_accounts ADD COLUMN next_fixed_interest_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '下一次定期结息时间'");
            log.info("数据库升级：user_bank_accounts 表新增 next_fixed_interest_at 字段");
        }
    }

    private void upgradeUserLessonCompletions() {
        if (!columnExists("user_lesson_completions", "accuracy")) {
            jdbcTemplate.execute("ALTER TABLE user_lesson_completions ADD COLUMN accuracy DOUBLE DEFAULT 0");
            log.info("数据库升级：user_lesson_completions 表新增 accuracy 字段");
        }
    }

    private void createPoemProgressTable() {
        if (!tableExists("poem_progress")) {
            jdbcTemplate.execute("""
                CREATE TABLE poem_progress (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL,
                  poem_id VARCHAR(64) NOT NULL,
                  type VARCHAR(16) NOT NULL COMMENT 'recite 或 dictation',
                  accuracy DOUBLE DEFAULT 0,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_user_poem_type (user_id, poem_id, type)
                )
                """);
            log.info("数据库升级：创建 poem_progress 表");
        }
    }

    private void createDailyCheckinsTable() {
        if (!tableExists("daily_checkins")) {
            jdbcTemplate.execute("""
                CREATE TABLE daily_checkins (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL,
                  screenshot_url VARCHAR(500) NOT NULL,
                  checkin_date DATE NOT NULL,
                  reward_coins INT DEFAULT 0,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_user_date (user_id, checkin_date)
                )
                """);
            log.info("数据库升级：创建 daily_checkins 表");
        }
    }

    private void seedCheckinRewardSetting() {
        seedCoinSetting("checkin_screenshot_reward", 3, "每日截图打卡奖励金币");
        seedCoinSetting("checkin_duolingo_reward", 3, "每日多邻国截图打卡奖励金币");
        seedCoinSetting("checkin_beiwords_reward", 3, "每日不背单词截图打卡奖励金币");
    }

    private void seedCoinSetting(String key, int value, String desc) {
        try {
            String sql = "SELECT 1 FROM coin_settings WHERE setting_key = ?";
            jdbcTemplate.queryForObject(sql, Integer.class, key);
        } catch (EmptyResultDataAccessException e) {
            jdbcTemplate.execute(
                "INSERT INTO coin_settings (setting_key, setting_value, description, updated_at) " +
                "VALUES ('" + key + "', " + value + ", '" + desc + "', NOW())");
            log.info("数据库升级：插入 {} 默认配置（{} 金币）", key, value);
        }
    }

    /**
     * 四科背诵（历史/地理/政治/生物）改用共用配置 knowledge_recite_*：
     * 首次迁移时继承 history_recite_* 的现值（设置页此前只开放历史），并清理不再读取的按科目旧键。
     */
    private void migrateKnowledgeReciteSettings() {
        String[][] items = {
                {"daily_new", "1", "历史/地理/政治/生物四科共用：每日新学量"},
                {"fill_threshold", "100", "历史/地理/政治/生物四科共用：填空达标正确率阈值(%)"},
                {"recite_threshold", "70", "历史/地理/政治/生物四科共用：背诵达标正确率阈值(%)"},
                {"dictation_threshold", "100", "历史/地理/政治/生物四科共用：默写达标正确率阈值(%)"},
        };
        for (String[] item : items) {
            String key = "knowledge_recite_" + item[0];
            if (jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM coin_settings WHERE setting_key = ?", Integer.class, key) == 0) {
                String value = item[1];
                try {
                    value = jdbcTemplate.queryForObject(
                            "SELECT setting_value FROM coin_settings WHERE setting_key = ?",
                            String.class, "history_recite_" + item[0]);
                } catch (EmptyResultDataAccessException ignored) {
                    // 旧键不存在时用默认值
                }
                jdbcTemplate.update(
                        "INSERT INTO coin_settings (setting_key, setting_value, description, updated_at) VALUES (?, ?, ?, NOW())",
                        key, value, item[2]);
                log.info("数据库升级：插入四科共用背诵配置 {} = {}", key, value);
            }
        }
        for (String subject : new String[]{"history", "geography", "politics", "biology"}) {
            for (String[] item : items) {
                jdbcTemplate.update("DELETE FROM coin_settings WHERE setting_key = ?",
                        subject + "_recite_" + item[0]);
            }
            jdbcTemplate.update("DELETE FROM coin_settings WHERE setting_key = ?", subject + "_recite_reward");
        }
    }

    /** 复习阶梯改为可配：播种默认 3 轮 {3,8,20}（减负版艾宾浩斯），四科共用 */
    private void seedReciteIntervalSettings() {
        seedCoinSetting(ReciteSchedule.ROUNDS_KEY, ReciteSchedule.INTERVALS.length,
                "四科共用：艾宾浩斯复习轮数(1-12)");
        for (int i = 1; i <= ReciteSchedule.INTERVALS.length; i++) {
            seedCoinSetting(ReciteSchedule.intervalKey(i), ReciteSchedule.INTERVALS[i - 1],
                    "四科共用：第 " + i + " 轮复习距上一轮天数");
        }
    }

    private void upgradeDailyCheckinsAddType() {
        if (!tableExists("daily_checkins")) return;

        if (!columnExists("daily_checkins", "checkin_type")) {
            jdbcTemplate.execute("ALTER TABLE daily_checkins ADD COLUMN checkin_type VARCHAR(30) NOT NULL DEFAULT 'general' AFTER user_id");
            try {
                jdbcTemplate.execute("ALTER TABLE daily_checkins DROP INDEX uk_user_date");
            } catch (Exception ignored) {}
            jdbcTemplate.execute("ALTER TABLE daily_checkins ADD UNIQUE KEY uk_user_date_type (user_id, checkin_date, checkin_type)");
            log.info("数据库升级：daily_checkins 表新增 checkin_type 字段");
        }
    }

    /**
     * 修复 task_events.event_type 列长度不足的问题。
     * "wrong_question_training_complete" 有 32 个字符，原 VARCHAR(20) 会截断导致任务进度上报失败。
     */
    private void upgradeTaskEventsEventType() {
        if (!tableExists("task_events")) return;
        try {
            String sql = "SELECT CHARACTER_MAXIMUM_LENGTH FROM information_schema.COLUMNS " +
                         "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'task_events' AND COLUMN_NAME = 'event_type'";
            Integer len = jdbcTemplate.queryForObject(sql, Integer.class);
            if (len != null && len < 50) {
                jdbcTemplate.execute("ALTER TABLE task_events MODIFY COLUMN event_type VARCHAR(50) NOT NULL COMMENT '事件类型'");
                log.info("数据库升级：task_events.event_type 列长度从 {} 扩展为 VARCHAR(50)", len);
            }
        } catch (Exception e) {
            log.warn("检查 task_events.event_type 列长度失败: {}", e.getMessage());
        }
    }

    /**
     * 数学视频闯关：视频关卡档案表 + 用户首次观看状态表 + 闯关达标阈值默认配置
     */
    private void upgradeMathVideoTables() {
        if (!tableExists("math_videos")) {
            jdbcTemplate.execute("""
                CREATE TABLE math_videos (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  video_id VARCHAR(32) NOT NULL UNIQUE COMMENT '视频关卡ID，如 mv001',
                  title VARCHAR(255) NOT NULL COMMENT '视频标题',
                  chapter_no INT NOT NULL DEFAULT 0 COMMENT '章号，列表按章分组',
                  order_no INT NOT NULL DEFAULT 0 COMMENT '序号，决定解锁顺序',
                  video_url VARCHAR(500) NOT NULL COMMENT '播放相对路径',
                  transcript MEDIUMTEXT COMMENT 'Whisper 转写文字稿（AI 出题原料）',
                  duration_sec INT DEFAULT 0 COMMENT '视频时长（秒）',
                  status TINYINT DEFAULT 1 COMMENT '1=上线 0=下线',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
                )
                """);
            log.info("数据库升级：创建 math_videos 表");
        }

        if (!tableExists("user_video_progress")) {
            jdbcTemplate.execute("""
                CREATE TABLE user_video_progress (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL,
                  video_id VARCHAR(32) NOT NULL,
                  first_watched TINYINT DEFAULT 0 COMMENT '首次是否完整看完',
                  first_watched_at DATETIME,
                  UNIQUE KEY uk_user_video (user_id, video_id)
                )
                """);
            log.info("数据库升级：创建 user_video_progress 表");
        }

        seedCoinSetting("challenge_accuracy_threshold", 70, "闯关达标正确率阈值(%)");
    }

    /**
     * math_videos 表新增 grade 年级列（7/8/9），默认 7：已有数据 mv001~mv150 均为七年级，
     * 八/九年级数据按 grade 隔离，各年级列表接口只返回本年级视频。
     */
    private void upgradeMathVideoGrade() {
        if (!tableExists("math_videos")) return;

        if (!columnExists("math_videos", "grade")) {
            jdbcTemplate.execute("ALTER TABLE math_videos ADD COLUMN grade TINYINT NOT NULL DEFAULT 7 COMMENT '年级（7/8/9）'");
            log.info("数据库升级：math_videos 表新增 grade 字段");
        }
    }

    /**
     * math_videos 表新增 subtitle_json 字幕时间轴列（与语文 chinese_videos.subtitle_json 同格式）。
     * 旧数据无字幕时为 NULL，接口返回空数组，前端隐藏字幕开关。
     */
    private void upgradeMathVideoSubtitle() {
        if (!tableExists("math_videos")) return;

        if (!columnExists("math_videos", "subtitle_json")) {
            jdbcTemplate.execute("ALTER TABLE math_videos ADD COLUMN subtitle_json LONGTEXT COMMENT '字幕时间轴JSON [{start,end,text}]'");
            log.info("数据库升级：math_videos 表新增 subtitle_json 字段");
        }
    }

    /** 语文视频闯关：视频关卡档案表（字幕/文字稿/PDF资料），观看进度复用 user_video_progress。 */
    private void createChineseVideoTable() {
        if (!tableExists("chinese_videos")) {
            jdbcTemplate.execute("""
                CREATE TABLE chinese_videos (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  video_id VARCHAR(64) NOT NULL UNIQUE COMMENT '业务ID，如 ch-zh-01',
                  title VARCHAR(255) NOT NULL COMMENT '视频标题',
                  chapter VARCHAR(64) NOT NULL COMMENT '章节名',
                  chapter_no INT NOT NULL DEFAULT 0 COMMENT '章节序号',
                  order_no INT NOT NULL DEFAULT 0 COMMENT '全局排序（按B站P编号）',
                  video_url VARCHAR(512) NOT NULL COMMENT '视频文件URL',
                  transcript LONGTEXT COMMENT '视频文字稿（用于AI出题）',
                  subtitle_json LONGTEXT COMMENT '字幕时间轴JSON [{start,end,text}]',
                  pdf_material LONGTEXT COMMENT '配套PDF教辅资料文本（用于AI出题）',
                  duration_sec INT DEFAULT 0 COMMENT '视频时长（秒）',
                  status TINYINT DEFAULT 1 COMMENT '1=上线 0=下线',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='语文闯关视频'
                """);
            log.info("数据库升级：创建 chinese_videos 表");
        }
    }

    /** 英语语法视频闯关：五篇、29 个顺序关卡，观看进度复用 user_video_progress。 */
    private void createEnglishVideoTable() {
        if (!tableExists("english_videos")) {
            jdbcTemplate.execute("""
                CREATE TABLE english_videos (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  video_id VARCHAR(64) NOT NULL UNIQUE COMMENT '业务ID，如 en-grammar-01',
                  title VARCHAR(255) NOT NULL COMMENT '视频标题',
                  section VARCHAR(64) NOT NULL COMMENT '篇章名',
                  section_no INT NOT NULL DEFAULT 0 COMMENT '篇章序号',
                  order_no INT NOT NULL DEFAULT 0 COMMENT '全局P序',
                  quiz_required TINYINT NOT NULL DEFAULT 1 COMMENT '1=看完需答题 0=先导篇仅观看',
                  video_url VARCHAR(512) NOT NULL COMMENT '视频文件URL',
                  transcript LONGTEXT COMMENT '完整文字稿，仅用于AI出题',
                  duration_sec INT DEFAULT 0 COMMENT '视频时长（秒）',
                  status TINYINT DEFAULT 1 COMMENT '1=上线 0=下线',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_english_video_order (order_no)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='英语语法闯关视频'
                """);
            log.info("数据库升级：创建 english_videos 表");
        }
    }

    /** 英语课程种子 SQL 使用 ON DUPLICATE KEY UPDATE，可在每次启动时安全同步文字稿与元数据。 */
    private void seedEnglishVideos() {
        try {
            ClassPathResource resource = new ClassPathResource("db/seed/english_videos_seed.sql");
            if (!resource.exists()) {
                log.warn("数据库升级：英语课程种子文件尚未生成");
                return;
            }
            String sql = new String(resource.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
            jdbcTemplate.execute(sql);
            Integer count = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM english_videos WHERE video_id LIKE 'en-grammar-%'", Integer.class);
            Integer ordered = jdbcTemplate.queryForObject(
                    "SELECT COUNT(DISTINCT order_no) FROM english_videos WHERE video_id LIKE 'en-grammar-%' " +
                            "AND order_no BETWEEN 1 AND 29", Integer.class);
            Integer quizCount = jdbcTemplate.queryForObject(
                    "SELECT SUM(quiz_required) FROM english_videos WHERE video_id LIKE 'en-grammar-%'", Integer.class);
            if (!Integer.valueOf(29).equals(count) || !Integer.valueOf(29).equals(ordered)
                    || !Integer.valueOf(27).equals(quizCount)) {
                throw new IllegalStateException("英语课程种子校验失败：应为29集连续P序，且27集需要测验");
            }
            log.info("数据库升级：英语语法课程 29 集种子数据同步完成");
        } catch (Exception e) {
            log.error("数据库升级：导入英语课程种子数据失败", e);
        }
    }

    /** 将已派发但尚未完成的旧“今日课文”同步为三科通用“今日课程”。 */
    private void syncMainlineCourseTaskText() {
        if (!tableExists("user_tasks")) return;
        try {
            int updated = jdbcTemplate.update("""
                    UPDATE user_tasks
                    SET task_name = '今日课程',
                        description = REPLACE(description, '课文练习', '学习闯关')
                    WHERE task_type = 'lesson_learning' AND status <> 2
                    """);
            if (updated > 0) log.info("数据库升级：已同步 {} 条每日主线课程任务文案", updated);
        } catch (Exception e) {
            log.warn("数据库升级：同步每日主线课程任务文案失败: {}", e.getMessage());
        }
    }

    /** 数学视频闯关题图片缓存，保存生成图片30天。 */
    private void createMathVideoImageCacheTable() {
        if (!tableExists("math_video_image_cache")) {
            jdbcTemplate.execute("""
                CREATE TABLE math_video_image_cache (
                  id BIGINT PRIMARY KEY AUTO_INCREMENT,
                  cache_key CHAR(64) NOT NULL UNIQUE COMMENT '题目和图片提示词的缓存哈希',
                  video_id VARCHAR(50) NOT NULL COMMENT '数学视频ID',
                  question_hash CHAR(64) NOT NULL COMMENT '题干哈希',
                  prompt_hash CHAR(64) NOT NULL COMMENT '最终图片提示词哈希',
                  model VARCHAR(64) NOT NULL DEFAULT 'gpt-image-2',
                  image_path VARCHAR(500) NOT NULL COMMENT '文件下载相对路径',
                  mime_type VARCHAR(64) NOT NULL DEFAULT 'image/png',
                  expires_at DATETIME NOT NULL,
                  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  INDEX idx_math_video_image_expire (expires_at),
                  INDEX idx_math_video_image_video (video_id)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数学视频闯关题图片缓存'
                """);
            log.info("数据库升级：创建 math_video_image_cache 表");
        }
    }

    /** 数学考试题配图缓存，保存生成图片30天。 */
    private void createExamQuestionImageCacheTable() {
        if (!tableExists("exam_question_image_cache")) {
            jdbcTemplate.execute("""
                CREATE TABLE exam_question_image_cache (
                  id BIGINT PRIMARY KEY AUTO_INCREMENT,
                  cache_key CHAR(64) NOT NULL UNIQUE COMMENT '题目和图片提示词的缓存哈希',
                  question_id VARCHAR(50) NOT NULL COMMENT '题目ID',
                  question_hash CHAR(64) NOT NULL COMMENT '题干哈希',
                  prompt_hash CHAR(64) NOT NULL COMMENT '最终图片提示词哈希',
                  model VARCHAR(64) NOT NULL DEFAULT 'gpt-image-2',
                  image_path VARCHAR(500) NOT NULL COMMENT '文件下载相对路径',
                  mime_type VARCHAR(64) NOT NULL DEFAULT 'image/png',
                  expires_at DATETIME NOT NULL,
                  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  INDEX idx_exam_question_image_expire (expires_at),
                  INDEX idx_exam_question_image_question (question_id)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数学考试题配图缓存'
                """);
            log.info("数据库升级：创建 exam_question_image_cache 表");
        }
    }

    /**
     * 生物识图题图库：预生成+人工审核的结构图，出题时直接引用。
     */
    private void createBiologyFigureLibraryTable() {
        if (!tableExists("biology_figure_library")) {
            jdbcTemplate.execute("""
                CREATE TABLE biology_figure_library (
                  id BIGINT PRIMARY KEY AUTO_INCREMENT,
                  name VARCHAR(100) NOT NULL COMMENT '图名（出题时引用的唯一标识）',
                  knowledge_point VARCHAR(100) NOT NULL DEFAULT '' COMMENT '所属知识点',
                  semester VARCHAR(10) NULL COMMENT '适用学期（上册/下册，空表示通用）',
                  image_path VARCHAR(500) NOT NULL COMMENT '文件下载相对路径',
                  figure_desc TEXT NULL COMMENT '图中标号与结构的对应描述，供出题AI使用',
                  status TINYINT NOT NULL DEFAULT 0 COMMENT '0=待审核 1=启用',
                  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  INDEX idx_biology_figure_status (status),
                  INDEX idx_biology_figure_semester (semester)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='生物识图题图库'
                """);
            log.info("数据库升级：创建 biology_figure_library 表");
        }
    }

    /**
     * 历史背诵（艾宾浩斯）：知识点表 + 用户进度表 + 默认配置
     */
    private void createHistoryReciteTables() {
        if (!tableExists("history_recite_points")) {
            jdbcTemplate.execute("CREATE TABLE history_recite_points (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "seq INT NOT NULL UNIQUE COMMENT '学习顺序 1-321', " +
                    "chapter VARCHAR(64) NOT NULL DEFAULT '' COMMENT '所属章节', " +
                    "title VARCHAR(255) NOT NULL DEFAULT '' COMMENT '题目标题', " +
                    "content TEXT COMMENT '完整内容，含{答案}占位符', " +
                    "is_table TINYINT NOT NULL DEFAULT 0 COMMENT '是否表格题', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP) COMMENT '历史背诵知识点'");
            log.info("数据库升级：创建 history_recite_points 表");
        }
        if (!tableExists("history_recite_records")) {
            jdbcTemplate.execute("CREATE TABLE history_recite_records (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "user_id BIGINT NOT NULL, " +
                    "point_id BIGINT NOT NULL, " +
                    "status VARCHAR(16) NOT NULL DEFAULT 'learning' COMMENT 'learning/graduated', " +
                    "stage INT NOT NULL DEFAULT 1 COMMENT '复习阶段 1-6，>6 毕业', " +
                    "first_learn_date DATE NOT NULL, " +
                    "last_review_date DATE NULL, " +
                    "due_date DATE NOT NULL, " +
                    "review_count INT NOT NULL DEFAULT 0, " +
                    "last_accuracy DECIMAL(5,2) NULL, " +
                    "last_coin_date DATE NULL COMMENT '最后发币日期（同日防重）', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                    "updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                    "UNIQUE KEY uk_user_point (user_id, point_id)) COMMENT '历史背诵进度'");
            log.info("数据库升级：创建 history_recite_records 表");
        }
        // 背诵配置已改为四科共用 knowledge_recite_*，播种见 migrateKnowledgeReciteSettings()
    }

    /**
     * 历史背诵：first_learn_date 改为允许 NULL。
     * 语义从「首次接触日期」改为「首次学会日期」——只有 stage 0→1（首次达标）才填，
     * 「今日新学完成」统计（first_learn_date = today）才不会把没学会的算进去。
     */
    private void upgradeHistoryReciteFirstLearnDateNullable() {
        if (!tableExists("history_recite_records")) return;
        try {
            String sql = "SELECT IS_NULLABLE FROM information_schema.COLUMNS " +
                    "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'history_recite_records' AND COLUMN_NAME = 'first_learn_date'";
            String nullable = jdbcTemplate.queryForObject(sql, String.class);
            if ("NO".equals(nullable)) {
                jdbcTemplate.execute("ALTER TABLE history_recite_records MODIFY COLUMN first_learn_date DATE NULL COMMENT '首次学会日期（stage 0→1 时填，未学会为空）'");
                log.info("数据库升级：history_recite_records.first_learn_date 改为允许 NULL（首次学会才记）");
            }
        } catch (Exception e) {
            log.warn("检查 history_recite_records.first_learn_date 可空性失败: {}", e.getMessage());
        }
    }

    /**
     * 政治背诵（艾宾浩斯）：知识点表 + 用户进度表 + 默认配置。
     * 与历史背诵同构，独立表/配置；调度算法复用 ReciteSchedule。
     */
    private void createPoliticsReciteTables() {
        if (!tableExists("politics_recite_points")) {
            jdbcTemplate.execute("CREATE TABLE politics_recite_points (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "seq INT NOT NULL UNIQUE COMMENT '学习顺序', " +
                    "chapter VARCHAR(64) NOT NULL DEFAULT '' COMMENT '所属章节', " +
                    "title VARCHAR(255) NOT NULL DEFAULT '' COMMENT '题目标题', " +
                    "content TEXT COMMENT '完整内容，含{答案}占位符', " +
                    "is_table TINYINT NOT NULL DEFAULT 0 COMMENT '是否表格题', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP) COMMENT '政治背诵知识点'");
            log.info("数据库升级：创建 politics_recite_points 表");
        }
        if (!tableExists("politics_recite_records")) {
            jdbcTemplate.execute("CREATE TABLE politics_recite_records (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "user_id BIGINT NOT NULL, " +
                    "point_id BIGINT NOT NULL, " +
                    "status VARCHAR(16) NOT NULL DEFAULT 'learning' COMMENT 'learning/graduated', " +
                    "stage INT NOT NULL DEFAULT 0 COMMENT '复习阶段 1-6，>6 毕业；0=新学未掌握', " +
                    "first_learn_date DATE NULL COMMENT '首次学会日期（stage 0→1 时填，未学会为空）', " +
                    "last_review_date DATE NULL, " +
                    "due_date DATE NOT NULL, " +
                    "review_count INT NOT NULL DEFAULT 0, " +
                    "last_accuracy DECIMAL(5,2) NULL, " +
                    "last_coin_date DATE NULL COMMENT '最后发币日期（同日防重）', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                    "updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                    "UNIQUE KEY uk_user_point (user_id, point_id)) COMMENT '政治背诵进度'");
            log.info("数据库升级：创建 politics_recite_records 表");
        }
        // 背诵配置已改为四科共用 knowledge_recite_*，播种见 migrateKnowledgeReciteSettings()
    }

    private boolean tableExists(String tableName) {
        try {
            String sql = "SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?";
            jdbcTemplate.queryForObject(sql, Integer.class, tableName);
            return true;
        } catch (EmptyResultDataAccessException e) {
            return false;
        }
    }

    /**
     * 修复背诵知识点的挖空数据（扫描 seed 生成，REPLACE 字面量替换、幂等）：
     * - 相邻空合并：{澶}{渊之盟}→{澶渊之盟}、{1997}{年}{7}{月}{1}{日}→{1997年7月1日}、数字拆空 {7}{000}→{7000}
     * - 序号标记空去花括号：{①}{句子}→①{句子}、{（1）}{句子}→（1）{句子}、{2、}→2、
     * - 编号前缀移出答案：{7.基因}→7.{基因}（避免只填"基因"被判错）
     * - 纯标记空去除：{*}→*（星号是重点标记，不是答案）
     * - 乱码拼音残迹修复：{匈奴、}{羯}{、鲜}{xian}{1}…→{匈奴、羯、鲜卑、羌、氐}
     * - 无挖空表格题补空：使其可正常判分（否则零作答即满分通过）
     * - 超长条目精简：地理「经纬网地图」条目内容缩短，旧库按字面量 REPLACE 对齐种子
     * 目前覆盖生物/地理/历史/政治四科；种子文件已同步修正，
     * 此迁移兜底已导入数据的旧库；content 与 title 同时更新。
     */
    private void fixRecitePointBlankData() {
        fixReciteBlanks("biology_recite_points", new String[][]{
                {"{*}", "*"},
                {"{7.基因}", "7.{基因}"},
                {"{18.南橘北枳是环境条件的改变使性状发生改变。* 袁隆平培育出杂交水稻}", "18.{南橘北枳是环境条件的改变使性状发生改变。* 袁隆平培育出杂交水稻}"},
                {"13.用手触摸蚯蚓的体壁，感觉体表有{黏液}；触摸蚯蚓的体节近腹面处，有{粗糙不平}的感觉，腹面的小突起是{刚毛}。{肌肉}和{刚毛}配合完成运动，刚毛不是运动器官，刚毛{辅助}运动。蚯蚓在玻璃板上运动{慢}，在糙纸上运动{快}。蚯蚓靠{湿润的体壁}呼吸。在观察过程中，经常用{浸水的湿棉球}轻擦蚯蚓的体表，有利于蚯蚓的{呼吸}。大雨过后蚯蚓爬出地面是为了{呼吸}。实验后，将蚯蚓放回{适合它们生存的自然环境}中。蚯蚓以植物的枯叶等为食，属于{分解者}。",
                        "13.用手触摸蚯蚓的体壁，感觉体表有{黏液}；触摸蚯蚓的体节近腹面处，有粗糙不平的感觉，腹面的小突起是{刚毛}。{肌肉}和{刚毛}配合完成运动，刚毛不是运动器官，刚毛{辅助}运动。蚯蚓在玻璃板上运动{慢}，在糙纸上运动{快}。蚯蚓靠{湿润的体壁}呼吸。在观察过程中，经常用{浸水的湿棉球}轻擦蚯蚓的体表，有利于蚯蚓的{呼吸}。大雨过后蚯蚓爬出地面是为了呼吸。实验后，将蚯蚓放回适合它们生存的自然环境中。蚯蚓以植物的枯叶等为食，属于{分解者}。"},
                {"学习行为：在{遗传因素}的基础上，通过{环境因素}的作用，由{生活经验}和{学习}而获得的行为。如：{蚯蚓走迷宫}、{黑猩猩钓取白蚁}、{动物绕道取食}、{乌鸦吃坚果时把坚果摔碎}、{猫、狗到固定地方大小便}。动物越{高等}，学习能力{越强}，学习行为越{复杂}，尝试与错误的次数{越少}。动物的{先天性行为}使动物适应环境得以生存和繁殖后代。动物的{学习行为}可以让它们更好地适应复杂环境的变化。先天性行为是学习行为的{基础}。",
                        "学习行为：在{遗传因素}的基础上，通过{环境因素}的作用，由{生活经验}和{学习}而获得的行为。如：{蚯蚓走迷宫}、黑猩猩钓取白蚁、动物绕道取食、乌鸦吃坚果时把坚果摔碎、猫、狗到固定地方大小便。动物越{高等}，学习能力{越强}，学习行为越{复杂}，尝试与错误的次数{越少}。动物的先天性行为使动物适应环境得以生存和繁殖后代。动物的{学习行为}可以让它们更好地适应复杂环境的变化。先天性行为是学习行为的{基础}。"},
        });
        fixReciteBlanks("geography_recite_points", new String[][]{
                {"{14、特别的省级行政区域}", "14、{特别的省级行政区域}"},
                {"{1.丰富的资源（煤、铁、石油）}", "1.{丰富的资源（煤、铁、石油）}"},
                {"{2.便利的水陆交通}", "2.{便利的水陆交通}"},
                {"{1.科技力量雄厚}", "1.{科技力量雄厚}"},
                {"{2.交通发达}", "2.{交通发达}"},
                {"{1.科技力量强大}", "1.{科技力量强大}"},
                {"{2.水陆交通便利}", "2.{水陆交通便利}"},
                {"{1.临近港澳、东南亚，多侨乡，有利于引进资金、先进技术和管理经验等。}", "1.{临近港澳、东南亚，多侨乡，有利于引进资金、先进技术和管理经验等。}"},
                {"{2.交通方便}", "2.{交通方便}"},
                {"{3.政策优势}", "3.{政策优势}"},
                // 兜底：三条无挖空的表格题（空气质量/民居/土地资源）此前
                // 零作答即满分通过并发币，补上挖空使其真正可测（与种子同步）
                {"与空气中所含污染物的数量有关，可以用污染指数来表示", "与空气中所含{污染物的数量}有关，可以用{污染指数}来表示"},
                {"北极地区因纽特人的冰屋|气候寒冷", "北极地区{因纽特人的冰屋}|气候寒冷"},
                {"黄土高原窑洞|冬冷夏热", "黄土高原{窑洞}|冬冷夏热"},
                {"竹楼（干栏式建筑）、东南亚高脚屋|气候湿热", "{竹楼}（干栏式建筑）、东南亚{高脚屋}|气候湿热"},
                {"青藏地区平顶碉房|冬寒夏凉", "青藏地区{平顶碉房}|冬寒夏凉"},
                {"土地资源总量丰富。|人均不足", "土地资源{总量丰富}。|{人均不足}"},
                {"我国土地类型齐全，有利于", "我国{土地类型齐全}，有利于"},
                {"我国耕地少，通常情况下难以利用的土地较多，后备耕地不足。", "我国{耕地少}，通常情况下难以利用的土地较多，{后备耕地不足}。"},
                // 精简超长条目「经纬网地图」（305字/12空 -> 155字/7空），种子已同步修正，
                // 此迁移对齐已导入数据的旧库，保证按内容对账可继续匹配
                {"（3）经纬网地图：\n①方格状或圆弧形经纬网图：\na经线指示南北方向，纬线指示东西方向\nb辨别南北纬：纬度数值向{北}递增的为{北纬}，向{南}递增的为{南纬}，同一纬线上的各点方向关系为正东正西。\nc辨别东西经：经度数值向{东}递增的为{东经}，向{西}递增的是{西经}，同一经线上的各点方向关系为正南正北。\n②以南北极为中心的经纬网图：\na 判别南北极：根据地球{自转}的方向{自西向东}，在北极上空看呈{逆}时针，在南极上空看呈{顺}时针。再依据极点判断南北方向\nb辨别东西：依据地球自转方向判断东西。顺着地球自转方向为东，反之为西。顺着地球自转方向，经度增加的为东经度，经度减小的为西经度。",
                        "（3）经纬网地图：\n①方格状或圆弧形经纬网图：经线指示南北方向，纬线指示东西方向；纬度数值向{北}递增的为{北纬}，经度数值向{东}递增的为{东经}。\n②以南北极为中心的经纬网图：地球自转方向为{自西向东}，北极上空看呈{逆}时针，南极上空看呈{顺}时针；顺着自转方向为东，经度增大的为东经，减小的为西经。"},
                {"|纬线和纬度|经线和经度\n形状|{圆}（与{赤道}平行）|{半圆}（连接{南北}极点）\n长度|从赤道向南北两极逐渐缩短，在南北两极缩成{一点}，其中{赤道}是最长纬线圈|经线长度都{相等}\n方向|纬线指示{东西}方向，所有纬线相互{平行}|经线指示{南北}方向，所有经线均相交于{南北极点}\n度数划分|范围：0°～90°（赤道为{0}°，南北极点各为{90}°） / 规律：向北增大是{北纬}，向南增大是{南纬} / （赤道向两极逐渐{增大}，赤道以北为{北纬}，赤道以南是{南纬}。）|范围：0°～180°（{东西经180°}是重合的，称180°经线；0°经线又叫{本初子午线}，是经度{起始}线。） / 规律：向东增大是{东经}，向西增大是{西经}（0°经线向东向西逐渐增大，其以东是{东经}，以西是{西经}）\n字母表示|赤道以北称北纬，用“{N}”表示 / 赤道以南称南纬，用“{S}”表示|0°经线以东是东经，用“{E}”表示 / 0°经线以西是西经，用“{W}”表示\n重要的经纬线|①赤道（0°纬线）：{南北半球}的分界线，赤道以北为北半球（北纬N都在北半球），赤道以南为南半球（南纬S都在南半球）。 / ②低、中、高纬度地区划分： / 低纬度地区：{0°～30°} / 中纬度地区：{30°～60°} / 高纬度地区：{60°～90°} / 南北回归线：{23.5°N、23.5°S} / ④南北极圈：{66.5°N、66.5°S}|①东半球与西半球划分界线：{20}°W和{160}°E构成的经线圈（经线圈：东经经线+西经经线=180°） / 西半球经度包括：160°E——180°——20°W / 东半球经度包括：20°W ——0°——160°E / 注：不用0°和180°组成的经线圈划分东西半球是因为该经线圈所经国家较多，为了尽量避免把{一个国家}划分到{两个半球}。",
                        "|纬线和纬度|经线和经度\n形状|圆（与赤道平行）|半圆（连接南北极点）\n长度|从赤道向南北两极逐渐缩短，在南北两极缩成一点，其中赤道是最长纬线圈|经线长度都相等\n方向|纬线指示{东西}方向，所有纬线相互平行|经线指示{南北}方向，所有经线均相交于南北极点\n度数划分|范围：0°～90° / 规律：向北增大是{北纬}，向南增大是南纬|范围：0°～180°（0°经线又叫{本初子午线}，180°经线东西经重合） / 规律：向东增大是{东经}，向西增大是西经\n字母表示|赤道以北称北纬，用“{N}”表示 / 赤道以南称南纬，用“{S}”表示|0°经线以东是东经，用“{E}”表示 / 0°经线以西是西经，用“{W}”表示\n重要的经纬线|①赤道（0°纬线）：{南北半球}的分界线 / ②低、中、高纬度地区划分：低纬度地区{0°～30°}、中纬度地区{30°～60°}、高纬度地区{60°～90°} / ③南北回归线：23.5°N、23.5°S / ④南北极圈：66.5°N、66.5°S|①东半球与西半球划分界线：{20}°W和{160}°E构成的经线圈 / ②不用0°和180°组成的经线圈划分东西半球，是为了避免把一个国家划分到两个半球"},
                {"|河段|开发|治理\n水能资源|主要集中在上游河段|“水能宝库” / 开发： / 修建三峡等水利工程|上游：四川宜宾到湖北宜昌的川江，滩多流急。 / 治理：修建三峡工程从根本上上改善了川江航道，万吨级船队可从长江入海口直达重庆。\n航运价值|上、中、下游 / 宜宾以下，四季通航|{“黄金水道”} / 1.长江是我国东西交通的大动脉。 / 2.干流航线和多条铁路及京杭运河相交，既沟通内地和沿海，又联系南北广大地区。 / 3.长江干支流形成纵横广阔的水运网，通航里程占全国内河航道总里程的2/3|中游：湖北枝城至湖南城陵矶的荆江河段有“九曲回肠”之称，河道蜿蜒蛇形，多沙滩浅洲，水流不畅，容易积水引发洪水。 / 人为原因：{围湖造田} / 治理：荆江大堤，裁弯取直 / {退田还湖}",
                        "|河段|开发|治理\n水能资源|主要集中在上游河段|“水能宝库” / 开发： / 修建三峡等水利工程|上游：四川宜宾到湖北宜昌的川江，滩多流急。 / 治理：修建三峡工程从根本上改善了川江航道，万吨级船队可从长江入海口直达重庆。\n航运价值|上、中、下游 / 宜宾以下，四季通航|{“黄金水道”} / 1.长江是我国东西交通的大动脉。 / 2.干流航线和多条铁路及京杭运河相交，既沟通内地和沿海，又联系南北广大地区。 / 3.长江干支流形成纵横广阔的水运网，通航里程占全国内河航道总里程的2/3|中游：湖北枝城至湖南城陵矶的荆江河段有“九曲回肠”之称，河道蜿蜒蛇形，多沙滩浅洲，水流不畅，容易积水引发洪水。 / 人为原因：{围湖造田} / 治理：荆江大堤，裁弯取直 / {退田还湖}"},
                {"地区|土地资源区域差异|自然原因\n东部湿润区和半湿润区|北方地区|以旱地为主的耕地类型|集中了全国90%以上的耕地和林地，是我国农、林、渔的主要分布区，土地利用程度很高。|{平原广阔，耕地多，但热量和降水较少}|{雨热同期，} / {土壤肥沃}\n东部湿润区和半湿润区|南方地区|以水田为主的耕地类型|集中了全国90%以上的耕地和林地，是我国农、林、渔的主要分布区，土地利用程度很高。|多丘陵、山地，水热条件优越|{雨热同期，} / {土壤肥沃}\n西北内陆|以草地和难以利用的土地为主|{光照充足，热量较为丰富，但由于远离海洋，气候干旱少雨，水源不足。}\n青藏高原|以草地和难以利用的土地为主|光照充足，但由于{海拔}高，热量不足",
                        "地区|土地资源区域差异|自然原因\n东部湿润区和半湿润区|北方地区|以旱地为主的耕地类型|集中了全国90%以上的耕地和林地，是我国农、林、渔的主要分布区，土地利用程度很高。|{平原广阔，耕地多，但热量和降水较少}|{雨热同期} / {土壤肥沃}\n东部湿润区和半湿润区|南方地区|以水田为主的耕地类型|集中了全国90%以上的耕地和林地，是我国农、林、渔的主要分布区，土地利用程度很高。|多丘陵、山地，水热条件优越|{雨热同期} / {土壤肥沃}\n西北内陆|以草地和难以利用的土地为主|{光照充足，热量较为丰富，但由于远离海洋，气候干旱少雨，水源不足。}\n青藏高原|以草地和难以利用的土地为主|光照充足，但由于{海拔}高，热量不足"},
                {"方向|铁路干线名称|起止点及途经城市\n{南北} / {干线}|{京沪线}|{北京—天津—济南—徐州—南京—上海}\n{南北} / {干线}|{京九线}|{北京—南昌—深圳—九龙（香港）}\n{南北} / {干线}|{京哈线}|{北京—天津—秦皇岛—沈阳—长春—哈尔滨}\n{南北} / {干线}|{京广线}|{北京—石家庄—郑州—武汉—长沙—株洲—广州}\n{南北} / {干线}|{太焦—焦柳线}|{太原—焦作—宜昌—柳州}\n{南北} / {干线}|{宝成—成昆线}|{宝鸡—成都—昆明}\n{东西} / {干线}|{京包—包兰线}|{北京—包头—兰州}\n{东西} / {干线}|{陇海—兰新线} / {（第二亚欧大陆桥东段）}|{连云港—徐州—郑州—西安—宝鸡—兰州} / {兰州—吐鲁番—乌鲁木齐—阿拉山口}\n{东西} / {干线}|{沪杭—浙赣—湘黔—贵昆线}|{上海—杭州—株洲—贵阳—昆明}\n{东西} / {干线}|{滨洲-滨绥线}|{满洲里—哈尔滨—绥芬河}",
                        "方向|铁路干线名称|起止点及途经城市\n南北干线|{京沪线}|北京—天津—济南—徐州—南京—上海\n南北干线|{京九线}|北京—南昌—深圳—九龙（香港）\n南北干线|{京哈线}|北京—天津—秦皇岛—沈阳—长春—哈尔滨\n南北干线|{京广线}|北京—石家庄—郑州—武汉—长沙—株洲—广州\n南北干线|{太焦—焦柳线}|太原—焦作—宜昌—柳州\n南北干线|{宝成—成昆线}|宝鸡—成都—昆明\n东西干线|{京包—包兰线}|北京—包头—兰州\n东西干线|{陇海—兰新线}（第二亚欧大陆桥东段）|连云港—徐州—郑州—西安—宝鸡—兰州—吐鲁番—乌鲁木齐—阿拉山口\n东西干线|{沪杭—浙赣—湘黔—贵昆线}|上海—杭州—株洲—贵阳—昆明\n东西干线|{滨洲-滨绥线}|满洲里—哈尔滨—绥芬河"},
                {"|秦岭—淮河以北|秦岭—淮河以南\n1月平均气温|{低于0︒C}|{高于0︒C}\n年降水量|{少于800mm多于400mm}|{高于800mm}\n干湿区|{半湿润区}|{湿润区}\n温度带|{暖温带}|{亚热带}\n气候类型|{温带季风气候}|{亚热带季风气候}\n植被类型|{温带落叶阔叶林}|{亚热带常绿阔叶林}\n河流冬季结冰（气温）|{有}|{无}\n河流流量（降水）|{流量小}|{流量大}\n耕地（农田）类型|{旱地}|{水田}\n主要地形|{平原、高原}|{平原、丘陵、高原、盆地}\n粮食作物|{小麦(玉米)}|{水稻}\n糖料作物|{甜菜（东北地区）}|{甘蔗}\n油料作物|{大豆（东北平原）、花生（华北平原）}|{油菜（长江中下游平原）}\n作物熟制|{一年一熟（东北平原）、两年三熟（华北平原）}|{一年两熟或三熟}\n交通运输|{陆运}|{水运}\n民居特点|{屋顶坡度小、墙体厚}|{屋顶坡度大、墙体高}",
                        "|秦岭—淮河以北|秦岭—淮河以南\n1月平均气温|{低于0︒C}|{高于0︒C}\n年降水量|{少于800mm多于400mm}|{高于800mm}\n干湿区|{半湿润区}|{湿润区}\n温度带|{暖温带}|{亚热带}\n气候类型|{温带季风气候}|{亚热带季风气候}\n植被类型|温带落叶阔叶林|亚热带常绿阔叶林\n河流冬季结冰（气温）|有|无\n河流流量（降水）|流量小|流量大\n耕地（农田）类型|{旱地}|{水田}\n主要地形|平原、高原|平原、丘陵、高原、盆地\n粮食作物|{小麦(玉米)}|{水稻}\n糖料作物|甜菜（东北地区）|甘蔗\n油料作物|大豆（东北平原）、花生（华北平原）|油菜（长江中下游平原）\n作物熟制|一年一熟（东北平原）、两年三熟（华北平原）|一年两熟或三熟\n交通运输|陆运|水运\n民居特点|屋顶坡度小、墙体厚|屋顶坡度大、墙体高"},
        });
        fixReciteBlanks("politics_recite_points", new String[][]{
                {"（3）中国是世界格局中的重要力量，正以新的{发展理念}、务实的{行动}推动着构建{人类命运共同体}的伟大进程。中国秉持“{和而不同}”的思想以及{共商共建共享}的全球治理观，倡导平等有序的{世界多极化}，倡导国际关系{民主化}，坚持国家不分{大小}、{强弱}、贫富一律{平等}，使世界向着{公平公正}、{多元}共治、{包容有序}的格局发展。\n（4）中国关于构建全球治理体系的探索与实践，为人类思考与建设未来提供了新的路径，对世界的和平与发展产生深远的影响。",
                        "（3）中国是世界格局中的重要力量，正以新的{发展理念}、务实的{行动}推动着构建{人类命运共同体}的伟大进程。中国秉持“{和而不同}”的思想以及{共商共建共享}的全球治理观，倡导平等有序的{世界多极化}，倡导国际关系民主化，坚持国家不分大小、强弱、贫富一律平等，使世界向着公平公正、多元共治、{包容有序}的格局发展。\n（4）中国关于构建全球治理体系的探索与实践，为人类思考与建设未来提供了新的路径，对世界的和平与发展产生深远的影响。"},
        });
        fixReciteBlanks("history_recite_points", new String[][]{
                {"{7}{000}", "{7000}"},
                {"{6}{000}", "{6000}"},
                {"{1}{905}", "{1905}"},
                {"{1}{775}", "{1775}"},
                {"{1}{776}", "{1776}"},
                {"{1}{783}", "{1783}"},
                {"{1}{9}", "{19}"},
                {"{县}{制}", "{县制}"},
                {"{耕}{织}", "{耕织}"},
                {"{主父}{偃}", "{主父偃}"},
                {"{罢黜百家，}{尊崇}{儒术}", "{罢黜百家，尊崇儒术}"},
                {"{匈奴、}{羯}{、鲜}{xian}{1}{卑、羌、}{氐}{di}{1}", "{匈奴、羯、鲜卑、羌、氐}"},
                {"{汉}{姻}", "{汉姻}"},
                {"{钟}{繇}", "{钟繇}"},
                {"{女史}{箴}{图}", "{女史箴图}"},
                {"{涿}{郡}", "{涿郡}"},
                {"{邗}{沟}", "{邗沟}"},
                {"{元}{昊}", "{元昊}"},
                {"{澶}{渊之盟}", "{澶渊之盟}"},
                {"{市}{舶}{司}", "{市舶司}"},
                {"{文天}{祥}", "{文天祥}"},
                {"{2}{亿两}", "{2亿两}"},
                {"{驱除}{鞑}{虏}", "{驱除鞑虏}"},
                {"{①}{促进马克思主义的传播与其同中国工人运动的结合}", "①{促进马克思主义的传播与其同中国工人运动的结合}"},
                {"{②}{为中国共产党的成立做了思想上干部上的准备}", "②{为中国共产党的成立做了思想上干部上的准备}"},
                {"{③}{是中国新民主主义革命的开端}", "③{是中国新民主主义革命的开端}"},
                {"{（1）}{确立了以毛泽东为核心的新的党中央的正确领导；}", "（1）{确立了以毛泽东为核心的新的党中央的正确领导；}"},
                {"{（2）}{挽救了党，挽救了红军，挽救了中国革命}", "（2）{挽救了党，挽救了红军，挽救了中国革命}"},
                {"{（3）}{成为中国共产党历史上一个生死攸关的转折点。}", "（3）{成为中国共产党历史上一个生死攸关的转折点。}"},
                {"{18}{九一八}", "18{九一八}"},
                {"{（1）}{是中国近代以来反抗外敌入侵第一次取得完全胜利的民族解放战争（性质）；}", "（1）{是中国近代以来反抗外敌入侵第一次取得完全胜利的民族解放战争（性质）；}"},
                {"{（2）}{中国战场是世界反法西斯战争的东方主战场}", "（2）{中国战场是世界反法西斯战争的东方主战场}"},
                {"{（3）}{中国的国际地位得到提高}", "（3）{中国的国际地位得到提高}"},
                {"{19}{世纪六七十年代}", "{19世纪六七十年代}"},
                {"{张}{謇}", "{张謇}"},
                {"{落后}{根源是}{半}{殖民地半封建社会；民族工业发展的}{条件是国家的独立}{自主}", "{落后根源是半殖民地半封建社会；民族工业发展的条件是国家的独立自主}"},
                {"{1}{）是新中国成立以来党的历史上最具有深远意义的伟大转折}", "1）{是新中国成立以来党的历史上最具有深远意义的伟大转折}"},
                {"{2}{）开启了改革开放和社会主义现代化建设新时期}", "2）{开启了改革开放和社会主义现代化建设新时期}"},
                {"{1、经济政策的调整必须实事求是，遵循经济客观规律}{2、}{生产关系的变革必须适应生产力的发展水平}", "{1、经济政策的调整必须实事求是，遵循经济客观规律}2、{生产关系的变革必须适应生产力的发展水平}"},
                {"{1、经济政策的调整必须实事求是，遵循经济客观规律}", "1、{经济政策的调整必须实事求是，遵循经济客观规律}"},
                {"{有}{中国特色的}", "{有中国特色的}"},
                {"{（1）}{中国共产党成立}{100}{年，全面建成小康社会；}", "（1）{中国共产党成立100年，全面建成小康社会；}"},
                {"{（2）}{中华人民共和国成立}{100}{年，建成富强民主文明和谐美丽的现代化强国，实现中华民族伟大复兴}", "（2）{中华人民共和国成立100年，建成富强民主文明和谐美丽的现代化强国，实现中华民族伟大复兴}"},
                {"{全面建成小康社会（}{2020}{年变为全面建设社会主义现代化国家）}", "{全面建成小康社会（2020年变为全面建设社会主义现代化国家）}"},
                {"{1997}{年}{7}{月}{1}{日}", "{1997年7月1日}"},
                {"{1999}{年}{12}{月}{20}{日}", "{1999年12月20日}"},
                {"{1971}{年}", "{1971年}"},
                {"{屠}{呦呦}", "{屠呦呦}"},
                {"{第}{一部}", "{第一部}"},
                {"{同形}{同性}", "{同形同性}"},
                {"{德}{谟}{克里特}", "{德谟克里特}"},
                {"{迪}{亚士}", "{迪亚士}"},
                {"{1861}{年}", "{1861年}"},
                {"{亚历山大二}{世}", "{亚历山大二世}"},
                {"{殖}{产兴业}", "{殖产兴业}"},
                {"{本}{茨}", "{本茨}"},
                {"{②科技是一把双}{刃}{剑，发展科技的同时要保护环境，走可持续发展道路}", "②{科技是一把双刃剑，发展科技的同时要保护环境，走可持续发展道路}"},
                // 兜底：①②③ 序号被合进答案的形态（旧版迁移产物与种子均存在），
                // 学生无法输入圈号序号，须将序号移出答案
                {"{①科学技术是第一生产力，科技推动社会进步}", "①{科学技术是第一生产力，科技推动社会进步}"},
                {"{②科技是一把双刃剑，发展科技的同时要保护环境，走可持续发展道路}", "②{科技是一把双刃剑，发展科技的同时要保护环境，走可持续发展道路}"},
                {"{③我们要坚持“科教兴国”战略，大力发展科技创新}", "③{我们要坚持“科教兴国”战略，大力发展科技创新}"},
                {"{远离战争；和平解决国际争端，加强国际合作与交流；科技是把双}{刃}{剑；反对霸权主义，维护世界和平。}", "{远离战争；和平解决国际争端，加强国际合作与交流；科技是把双刃剑；反对霸权主义，维护世界和平。}"},
                {"{①}{对人类历史}", "①{对人类历史}"},
                {"{②}{对世界}", "②{对世界}"},
                {"{是人类历史上规模空前的战争，给人类社会带来巨大灾难；彻底粉碎法西斯主义和军国主义称霸世界的野心；彻底}{结束殖民历史；对维护世界和平，促进共同发展产生深远影响}", "{是人类历史上规模空前的战争，给人类社会带来巨大灾难；彻底粉碎法西斯主义和军国主义称霸世界的野心；彻底结束殖民历史；对维护世界和平，促进共同发展产生深远影响}"},
                {"{（1）}{要善于抓住机遇，注意加强国际经济交流与合作；}", "（1）{要善于抓住机遇，注意加强国际经济交流与合作；}"},
                {"{（2）}{要发展教育}", "（2）{要发展教育}"},
                {"{（3）}{坚持改革开放，制定符合国情的经济发展战略。}", "（3）{坚持改革开放，制定符合国情的经济发展战略。}"},
                {"{1991}{年}", "{1991年}"},
                {"{2001}{年}", "{2001年}"},
                {"{一}{超多强}", "{一超多强}"},
                {"类别|朝代|代表人物|著作|贡献\n数学|{南朝}|{祖冲之}|缀数|{世界上第一次把圆周率计算到小数点后第七位}\n天文学|南朝|祖冲之|大明历|\n农学|北朝|{贾思勰}|{齐民要术}|我国现存最早的第一部完整的{农业科学著作}\n地理|北魏|{郦道元}|{水经注}|综合性的{地理}学专著\n书法|曹魏|{钟繇}yao2|宜示表|独创{楷书}书法\n|{东晋}|{王羲之}|{兰亭集序}|笔势“票若浮云、矫若惊龙”；《{兰亭集序}》有“天下{第一行书}”的美誉；王羲之被称为“{书圣}”\n绘画|{东晋}|{顾恺之}|{女史箴图}；洛神赋图|\n石窟艺术|北朝|||山西大同的{云冈}石窟；河南洛阳的{龙门}石窟",
                        "类别|朝代|代表人物|著作|贡献\n数学|南朝|{祖冲之}|缀数|世界上第一次把圆周率计算到小数点后第七位\n天文学|南朝|祖冲之|大明历|\n农学|北朝|{贾思勰}|{齐民要术}|我国现存最早的第一部完整的农业科学著作\n地理|北魏|{郦道元}|{水经注}|综合性的地理学专著\n书法|曹魏|{钟繇}|宜示表|独创楷书书法\n|东晋|{王羲之}|兰亭集序|笔势“飘若浮云、矫若惊龙”；《兰亭集序》有“天下第一行书”的美誉；王羲之被称为“书圣”\n绘画|东晋|{顾恺之}|{女史箴图}；洛神赋图|\n石窟艺术|北朝|||山西大同的{云冈}石窟；河南洛阳的{龙门}石窟"},
                {"阶段|时间|原因\n产生|{19世纪六七十年代}|鸦片战争后外国资本\n初步发展|甲午中日战争后（{《马关条约》}的签订）|外国在华开办工厂刺激了张謇等中国人走上{“实业救国”}道路\n黄金时期|{一战}期间（短暂的{春天}）|辛亥革命后，中华民国临时政府鼓励发展实业；一战期间，西方列强忙于战事，暂时放松对中国的经济侵略\n再度受挫|一战后到解放前|一战后帝国主义经济势力卷土重来；国民党统治时期，{帝国主义、封建主义和官僚资本主义}三座大山的压迫\n企业家|{张謇}（状元实业家，创办大生纱厂）；{荣宗敬}和荣德胜——荣氏兄弟（纺织业和面粉业）；{卢作孚}（中国航运业先驱）；{侯德榜}（侯氏制碱法的创始人）\n特点|1、总体落后，资金少、规模小、技术差；2产业分布不平衡：轻工业为主，重工业基础薄弱；3、地区分布不平衡lshx\n认识|{落后根源是半殖民地半封建社会；民族工业发展的条件是国家的独立自主}",
                        "阶段|时间|原因\n产生|{19世纪六七十年代}|鸦片战争后外国资本\n初步发展|甲午中日战争后（{《马关条约》}的签订）|外国在华开办工厂刺激了张謇等中国人走上{“实业救国”}道路\n黄金时期|{一战}期间（短暂的{春天}）|辛亥革命后，中华民国临时政府鼓励发展实业；一战期间，西方列强忙于战事，暂时放松对中国的经济侵略\n再度受挫|一战后到解放前|一战后帝国主义经济势力卷土重来；国民党统治时期，{帝国主义、封建主义和官僚资本主义}三座大山的压迫\n企业家|{张謇}（状元实业家，创办大生纱厂）；{荣宗敬}和荣德胜——荣氏兄弟（纺织业和面粉业）；{卢作孚}（中国航运业先驱）；{侯德榜}（侯氏制碱法的创始人）\n特点|1、总体落后，资金少、规模小、技术差；2、产业分布不平衡：轻工业为主，重工业基础薄弱；3、地区分布不平衡\n认识|{落后根源是半殖民地半封建社会；民族工业发展的条件是国家的独立自主}"},
                {"（5）文艺作品\n类别|人物及代表作品\n文学|{鲁迅}|白话小说{《狂人日记》}；讨伐封建主义的檄文；《{阿Q正传}》批判国民性问题\n|郭沫若{《女神》}；矛盾{《子夜》}；曹禺{《雷雨》}；巴金{《家》}；老舍{《骆驼祥子》}革命文学：赵树理{《小二黑结婚》《李有才板话》}；丁玲{《太阳照在桑干河上》}；周立波{《暴风骤雨》}\n绘画|齐白石|擅长绘花鸟草虫，《{虾}》\n|徐悲鸿|{《田横五百士》}；{《愚公移山》}\n音乐|聂耳|{《义勇军进行曲》}（{田汉}作词，国歌）\n|冼星海|{《黄河大合唱》}\n|歌剧|{《白毛女》}\n电影|{《定军山》}（{1905}年，中国自己拍摄的第一部无声电影）\n|{《歌女红牡丹》}（1931年，中国自己拍摄的第一部有声电影）\n|《十字街头》《马路天使》《渔光曲》等",
                        "（5）文艺作品\n类别|人物及代表作品\n文学|{鲁迅}|白话小说{《狂人日记》}；讨伐封建主义的檄文；《{阿Q正传}》批判国民性问题\n|郭沫若{《女神》}；茅盾{《子夜》}；曹禺{《雷雨》}；巴金{《家》}；老舍{《骆驼祥子》}革命文学：赵树理《小二黑结婚》《李有才板话》；丁玲《太阳照在桑干河上》；周立波《暴风骤雨》\n绘画|齐白石|擅长绘花鸟草虫，《{虾}》\n|徐悲鸿|《田横五百士》；{《愚公移山》}\n音乐|聂耳|{《义勇军进行曲》}（{田汉}作词，国歌）\n|冼星海|{《黄河大合唱》}\n|歌剧|{《白毛女》}\n电影|{《定军山》}（{1905}年，中国自己拍摄的第一部无声电影）\n|{《歌女红牡丹》}（1931年，中国自己拍摄的第一部有声电影）\n|《十字街头》《马路天使》《渔光曲》等"},
        });
    }

    /** 对单科背诵表执行挖空数据修复对（保序执行，content 与 title 同时 REPLACE）。 */
    private void fixReciteBlanks(String tableName, String[][] fixes) {
        int total = 0;
        for (String[] fix : fixes) {
            try {
                int updated = jdbcTemplate.update(
                        "UPDATE " + tableName
                                + " SET content = REPLACE(content, ?, ?), title = REPLACE(title, ?, ?)"
                                + " WHERE content LIKE ? OR title LIKE ?",
                        fix[0], fix[1], fix[0], fix[1], "%" + fix[0] + "%", "%" + fix[0] + "%");
                if (updated > 0) {
                    log.info("数据库升级：{} 挖空修复 {} -> {}，更新 {} 行", tableName, fix[0], fix[1], updated);
                }
                total += updated;
            } catch (Exception e) {
                log.warn("数据库升级：{} 挖空修复失败 {}: {}", tableName, fix[0], e.getMessage());
            }
        }
        if (total == 0) {
            log.info("数据库升级：{} 挖空数据无需修复", tableName);
        }
    }

    /** 背诵知识点表 + 对应学习记录表。 */
    private record ReciteTable(String points, String records, String seedResource) {
    }

    private record ReciteDbRow(long id, int seq, String chapter, String title, String content, boolean table) {
    }

    /**
     * 四科背诵种子「超长条目拆分」同步到存量库（幂等）。
     * <p>种子文件中的超长条目（如地理"地球公转产生的现象"约 780 字/50 挖空）已拆分为
     * 小条目以降低每日背诵量；已灌数据的库仍是旧的大条目。这里按内容对账
     * （{@link ReciteSeedSupport}：各部分去换行拼接须精确等于原 content）：
     * 原行就地改写为第一部分，其余部分插入为新行，学习记录按以下规则迁移——
     * <ul>
     *   <li>已毕业 → 拆出的新部分全部标毕业（不重背）；</li>
     *   <li>学习中（stage≥1）→ 原行继承进度，其余部分从头学；</li>
     *   <li>stage=0（新学未掌握）→ 删除记录，全部从头学。</li>
     * </ul>
     * <p>安全保证：对账不一致时整表跳过并告警（不阻断启动、绝不误删）；
     * 对账与重编号在单事务内执行；对账一致且无差异时不产生任何写操作。
     */
    private void reconcileRecitePointsWithSeed() {
        ReciteTable[] tables = {
                new ReciteTable("history_recite_points", "history_recite_records", "db/seed/history_recite_points_seed.sql"),
                new ReciteTable("politics_recite_points", "politics_recite_records", "db/seed/politics_recite_points_seed.sql"),
                new ReciteTable("biology_recite_points", "biology_recite_records", "db/seed/biology_recite_points_seed.sql"),
                new ReciteTable("geography_recite_points", "geography_recite_records", "db/seed/geography_recite_points_seed.sql"),
        };
        for (ReciteTable t : tables) {
            reconcileReciteTable(t);
        }
    }

    private void reconcileReciteTable(ReciteTable t) {
        List<ReciteSeedSupport.SeedRow> seeds;
        try {
            String sql = new String(new ClassPathResource(t.seedResource()).getInputStream().readAllBytes(),
                    StandardCharsets.UTF_8);
            seeds = ReciteSeedSupport.parseSeed(sql);
        } catch (Exception e) {
            log.error("数据库升级：读取种子 {} 失败，跳过对账", t.seedResource(), e);
            return;
        }
        try {
            List<ReciteDbRow> rows = jdbcTemplate.query(
                    "SELECT id, seq, chapter, title, content, is_table FROM " + t.points() + " ORDER BY seq, id",
                    (rs, n) -> new ReciteDbRow(rs.getLong(1), rs.getInt(2), rs.getString(3),
                            rs.getString(4), rs.getString(5), rs.getInt(6) == 1));
            if (rows.isEmpty()) {
                return; // 空表由 seedRecitePointsIfEmpty 负责导入
            }
            List<String> contents = rows.stream().map(ReciteDbRow::content).toList();
            List<ReciteSeedSupport.Op> plan = ReciteSeedSupport.plan(seeds, contents);
            boolean needsWork = plan.stream().anyMatch(op -> op.type() != ReciteSeedSupport.OpType.KEEP)
                    || keepRowsDifferFromSeed(rows, seeds, plan);
            if (!needsWork) {
                log.info("数据库升级：{} 与种子一致（{} 条），无需对账", t.points(), rows.size());
                return;
            }
            log.info("数据库升级：{} 开始按种子对账（拆分超长条目，{} 行 -> {} 条）...",
                    t.points(), rows.size(), seeds.size());
            transactionTemplate.executeWithoutResult(status ->
                    applyRecitePlan(t, seeds, rows, plan));
            log.info("数据库升级：{} 对账完成", t.points());
        } catch (Exception e) {
            log.error("数据库升级：{} 按种子对账失败，整表跳过（不阻断启动，下次启动重试）", t.points(), e);
        }
    }

    /** 无拆分时仍需检查 KEEP 行的字段是否与种子完全一致（不一致则更新对齐）。 */
    private boolean keepRowsDifferFromSeed(List<ReciteDbRow> rows, List<ReciteSeedSupport.SeedRow> seeds,
                                           List<ReciteSeedSupport.Op> plan) {
        for (ReciteSeedSupport.Op op : plan) {
            if (op.type() != ReciteSeedSupport.OpType.KEEP) {
                continue;
            }
            ReciteDbRow row = rows.get(op.dbIndex());
            ReciteSeedSupport.SeedRow s = seeds.get(op.seedFrom());
            if (!row.content().equals(s.content()) || !row.title().equals(s.title())
                    || !row.chapter().equals(s.chapter()) || row.table() != s.table()) {
                return true;
            }
        }
        return false;
    }

    private void applyRecitePlan(ReciteTable t, List<ReciteSeedSupport.SeedRow> seeds,
                                 List<ReciteDbRow> rows, List<ReciteSeedSupport.Op> plan) {
        List<Long> expectedOrder = new ArrayList<>(seeds.size());
        int tmpSeq = 0;
        for (ReciteSeedSupport.Op op : plan) {
            switch (op.type()) {
                case KEEP -> {
                    ReciteDbRow row = rows.get(op.dbIndex());
                    ReciteSeedSupport.SeedRow s = seeds.get(op.seedFrom());
                    expectedOrder.add(row.id());
                    if (!row.content().equals(s.content()) || !row.title().equals(s.title())
                            || !row.chapter().equals(s.chapter()) || row.table() != s.table()) {
                        jdbcTemplate.update("UPDATE " + t.points()
                                        + " SET content=?, title=?, chapter=?, is_table=? WHERE id=?",
                                s.content(), s.title(), s.chapter(), s.table() ? 1 : 0, row.id());
                    }
                }
                case SPLIT -> {
                    ReciteDbRow row = rows.get(op.dbIndex());
                    ReciteSeedSupport.SeedRow first = seeds.get(op.seedFrom());
                    jdbcTemplate.update("UPDATE " + t.points()
                                    + " SET content=?, title=?, is_table=? WHERE id=?",
                            first.content(), first.title(), first.table() ? 1 : 0, row.id());
                    expectedOrder.add(row.id());
                    boolean hasGraduated = Boolean.TRUE.equals(jdbcTemplate.queryForObject(
                            "SELECT COUNT(*) > 0 FROM " + t.records()
                                    + " WHERE point_id=? AND (status='graduated' OR stage>6)",
                            Boolean.class, row.id()));
                    jdbcTemplate.update("DELETE FROM " + t.records() + " WHERE point_id=? AND stage=0", row.id());
                    for (int i = op.seedFrom() + 1; i <= op.seedTo(); i++) {
                        long newId = insertRecitePoint(t.points(), seeds.get(i), --tmpSeq);
                        expectedOrder.add(newId);
                        if (hasGraduated) {
                            jdbcTemplate.update("INSERT INTO " + t.records()
                                            + " (user_id, point_id, status, stage, first_learn_date, last_review_date,"
                                            + " due_date, review_count, last_accuracy)"
                                            + " SELECT user_id, ?, status, stage, first_learn_date, last_review_date,"
                                            + " due_date, review_count, last_accuracy"
                                            + " FROM " + t.records()
                                            + " WHERE point_id=? AND (status='graduated' OR stage>6)",
                                    newId, row.id());
                        }
                    }
                    log.info("数据库升级：{} 拆分点 id={}「{}」-> {} 个小条目",
                            t.points(), row.id(), first.title(), op.seedTo() - op.seedFrom() + 1);
                }
                case INSERT_TAIL -> {
                    for (int i = op.seedFrom(); i <= op.seedTo(); i++) {
                        expectedOrder.add(insertRecitePoint(t.points(), seeds.get(i), --tmpSeq));
                    }
                }
            }
        }
        renumberReciteSeq(t.points(), expectedOrder);
    }

    private long insertRecitePoint(String pointsTable, ReciteSeedSupport.SeedRow s, int tmpSeq) {
        KeyHolder kh = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO " + pointsTable + " (seq, chapter, title, content, is_table, created_at)"
                            + " VALUES (?,?,?,?,?,?)",
                    Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, tmpSeq);
            ps.setString(2, s.chapter());
            ps.setString(3, s.title());
            ps.setString(4, s.content());
            ps.setInt(5, s.table() ? 1 : 0);
            ps.setString(6, s.createdAt());
            return ps;
        }, kh);
        return kh.getKey().longValue();
    }

    /**
     * 按对账后的目标顺序重编 seq（1..N）。seq 有 UNIQUE 约束，
     * 先把正数 seq 映射为互不冲突的负数，再按序赋 1..N。
     */
    private void renumberReciteSeq(String pointsTable, List<Long> expectedOrder) {
        Integer total = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM " + pointsTable, Integer.class);
        if (total == null || total != expectedOrder.size()) {
            throw new IllegalStateException(pointsTable + " 行数 " + total + " 与预期 " + expectedOrder.size() + " 不符");
        }
        jdbcTemplate.update("UPDATE " + pointsTable + " SET seq = -(seq + 2000000) WHERE seq > 0");
        for (int i = 0; i < expectedOrder.size(); i++) {
            jdbcTemplate.update("UPDATE " + pointsTable + " SET seq = ? WHERE id = ?", i + 1, expectedOrder.get(i));
        }
    }

    /**
     * 背诵知识点 seed：表为空时从 classpath 导入种子数据（幂等）。
     * <p>修复「本地手动导过 seed、云端/新环境漏导导致科目内容空白、加载不了」的反复踩坑：
     * 历史/政治/生物/地理背诵知识点表的数据以前只能靠手动 {@code 导入数据.bat} 灌入，
     * 生产环境从未导入，对应接口返回空 → 前端显示「加载不了」。
     * <p>安全保证：
     * <ul>
     *   <li>仅在表为空时执行，绝不 TRUNCATE、DELETE；</li>
     *   <li>完全不触碰 *_recite_records 用户进度表；</li>
     *   <li>seed 文件本身用 INSERT IGNORE，重复执行也安全；</li>
     *   <li>导入失败只记日志、不中断其他迁移，下次启动会重试。</li>
     * </ul>
     */
    private void seedRecitePointsIfEmpty(String tableName, String classpathResource) {
        Integer count;
        try {
            count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM " + tableName, Integer.class);
        } catch (Exception e) {
            log.warn("数据库升级：检查 {} 行数失败，跳过 seed: {}", tableName, e.getMessage());
            return;
        }
        if (count == null || count == 0) {
            try {
                ClassPathResource res = new ClassPathResource(classpathResource);
                String sql = new String(res.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
                jdbcTemplate.execute(sql);
                log.info("数据库升级：{} 表为空，已从 {} 导入种子数据", tableName, classpathResource);
            } catch (Exception e) {
                log.error("数据库升级：导入 {} 种子数据失败", classpathResource, e);
            }
        } else {
            log.info("数据库升级：{} 表已有 {} 条数据，跳过 seed", tableName, count);
        }
    }

    private void createWeComSettingsTable() {
        if (!tableExists("wecom_settings")) {
            jdbcTemplate.execute("""
                CREATE TABLE wecom_settings (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  setting_key VARCHAR(64) NOT NULL UNIQUE,
                  setting_value TEXT,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                )
                """);
            log.info("数据库升级：创建 wecom_settings 表（企业微信配置）");
        }

        // 企业微信 corp_id / agent_id 由管理员在 App 设置页填写，勿硬编码真实值（会泄露到公开仓库）。
        // seedWeComSetting 仅在 key 不存在时插入，改为空值不会覆盖生产库已配置的真实值。
        seedWeComSetting("corp_id", "");
        seedWeComSetting("agent_id", "");
        seedWeComSetting("secret", "");
    }

    private void createAiSettingsTable() {
        if (!tableExists("ai_settings")) {
            jdbcTemplate.execute("""
                CREATE TABLE ai_settings (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  setting_key VARCHAR(64) NOT NULL UNIQUE,
                  setting_value TEXT,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                )
                """);
            log.info("数据库升级：创建 ai_settings 表（AI 文本/图片模型配置）");
        }
    }

    private void seedWeComSetting(String key, String value) {
        try {
            String sql = "SELECT 1 FROM wecom_settings WHERE setting_key = ?";
            jdbcTemplate.queryForObject(sql, Integer.class, key);
        } catch (EmptyResultDataAccessException e) {
            jdbcTemplate.update(
                "INSERT INTO wecom_settings (setting_key, setting_value, updated_at) VALUES (?, ?, NOW())",
                key, value
            );
            log.info("数据库升级：插入 wecom_settings 默认配置 {} = '{}'", key, value);
        }
    }

    /**
     * chat_conversations 表新增 language 字段（中文/英文）
     */
    private void upgradeChatConversationsAddLanguage() {
        if (!tableExists("chat_conversations")) return;

        if (!columnExists("chat_conversations", "language")) {
            jdbcTemplate.execute("ALTER TABLE chat_conversations ADD COLUMN language VARCHAR(10) NOT NULL DEFAULT 'zh' COMMENT '对话语言：zh=中文 en=英文'");
            log.info("数据库升级：chat_conversations 表新增 language 字段");
        }
    }

    /**
     * 生物背诵（艾宾浩斯）：知识点表 + 用户进度表 + 默认配置。
     */
    private void createBiologyReciteTables() {
        if (!tableExists("biology_recite_points")) {
            jdbcTemplate.execute("CREATE TABLE biology_recite_points (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "seq INT NOT NULL UNIQUE COMMENT '学习顺序', " +
                    "chapter VARCHAR(64) NOT NULL DEFAULT '' COMMENT '所属章节', " +
                    "title VARCHAR(255) NOT NULL DEFAULT '' COMMENT '题目标题', " +
                    "content TEXT COMMENT '完整内容，含{答案}占位符', " +
                    "is_table TINYINT NOT NULL DEFAULT 0 COMMENT '是否表格题', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP) COMMENT '生物背诵知识点'");
            log.info("数据库升级：创建 biology_recite_points 表");
        }
        if (!tableExists("biology_recite_records")) {
            jdbcTemplate.execute("CREATE TABLE biology_recite_records (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "user_id BIGINT NOT NULL, " +
                    "point_id BIGINT NOT NULL, " +
                    "status VARCHAR(16) NOT NULL DEFAULT 'learning' COMMENT 'learning/graduated', " +
                    "stage INT NOT NULL DEFAULT 0 COMMENT '复习阶段 1-6，>6 毕业；0=新学未掌握', " +
                    "first_learn_date DATE NULL COMMENT '首次学会日期（stage 0→1 时填，未学会为空）', " +
                    "last_review_date DATE NULL, " +
                    "due_date DATE NOT NULL, " +
                    "review_count INT NOT NULL DEFAULT 0, " +
                    "last_accuracy DECIMAL(5,2) NULL, " +
                    "last_coin_date DATE NULL COMMENT '最后发币日期（同日防重）', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                    "updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                    "UNIQUE KEY uk_user_point (user_id, point_id)) COMMENT '生物背诵进度'");
            log.info("数据库升级：创建 biology_recite_records 表");
        }
        // 背诵配置已改为四科共用 knowledge_recite_*，播种见 migrateKnowledgeReciteSettings()
    }

    /**
     * 地理背诵（艾宾浩斯）：知识点表 + 用户进度表 + 默认配置。
     */
    private void createGeographyReciteTables() {
        if (!tableExists("geography_recite_points")) {
            jdbcTemplate.execute("CREATE TABLE geography_recite_points (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "seq INT NOT NULL UNIQUE COMMENT '学习顺序', " +
                    "chapter VARCHAR(64) NOT NULL DEFAULT '' COMMENT '所属章节', " +
                    "title VARCHAR(255) NOT NULL DEFAULT '' COMMENT '题目标题', " +
                    "content TEXT COMMENT '完整内容，含{答案}占位符', " +
                    "is_table TINYINT NOT NULL DEFAULT 0 COMMENT '是否表格题', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP) COMMENT '地理背诵知识点'");
            log.info("数据库升级：创建 geography_recite_points 表");
        }
        if (!tableExists("geography_recite_records")) {
            jdbcTemplate.execute("CREATE TABLE geography_recite_records (" +
                    "id BIGINT PRIMARY KEY AUTO_INCREMENT, " +
                    "user_id BIGINT NOT NULL, " +
                    "point_id BIGINT NOT NULL, " +
                    "status VARCHAR(16) NOT NULL DEFAULT 'learning' COMMENT 'learning/graduated', " +
                    "stage INT NOT NULL DEFAULT 0 COMMENT '复习阶段 1-6，>6 毕业；0=新学未掌握', " +
                    "first_learn_date DATE NULL COMMENT '首次学会日期（stage 0→1 时填，未学会为空）', " +
                    "last_review_date DATE NULL, " +
                    "due_date DATE NOT NULL, " +
                    "review_count INT NOT NULL DEFAULT 0, " +
                    "last_accuracy DECIMAL(5,2) NULL, " +
                    "last_coin_date DATE NULL COMMENT '最后发币日期（同日防重）', " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                    "updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                    "UNIQUE KEY uk_user_point (user_id, point_id)) COMMENT '地理背诵进度'");
            log.info("数据库升级：创建 geography_recite_records 表");
        }
        // 背诵配置已改为四科共用 knowledge_recite_*，播种见 migrateKnowledgeReciteSettings()
    }

    /**
     * 任务系统 v2：每日任务三槽位（mainline / practice / review）。
     * task_definitions 与 user_tasks 各加 task_slot 列；
     * 槽位数据由 TaskDefinitionInitializer 启动时同步，此处只负责建列。
     * 幂等：列已存在则跳过。
     */
    private void upgradeTaskSystemV2() {
        if (tableExists("task_definitions") && !columnExists("task_definitions", "task_slot")) {
            jdbcTemplate.execute("ALTER TABLE task_definitions ADD COLUMN task_slot VARCHAR(20) DEFAULT NULL COMMENT '每日任务槽位: mainline/practice/review'");
            log.info("数据库升级：task_definitions 新增 task_slot 字段");
        }
        if (tableExists("user_tasks") && !columnExists("user_tasks", "task_slot")) {
            jdbcTemplate.execute("ALTER TABLE user_tasks ADD COLUMN task_slot VARCHAR(20) DEFAULT NULL COMMENT '每日任务槽位快照'");
            log.info("数据库升级：user_tasks 新增 task_slot 字段");
        }
    }

    /**
     * 提现功能：用户个人收款码表 + 提现申请表。
     * <p>提现配置（兑换比例/超时/Vmq 地址密钥）走 app_settings 表，由 AppSettingService 带默认值读取，
     * 无需在此 seed；管理员通过 AdminWithdrawController 写入。
     */
    private void createWithdrawTables() {
        if (!tableExists("user_pay_qrcodes")) {
            jdbcTemplate.execute("""
                CREATE TABLE user_pay_qrcodes (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL,
                  channel VARCHAR(16) NOT NULL COMMENT 'alipay/wechat',
                  image_url VARCHAR(500) NOT NULL COMMENT '/api/file/download/xxx',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_user_channel (user_id, channel)
                ) COMMENT '用户个人收款码'
                """);
            log.info("数据库升级：创建 user_pay_qrcodes 表");
        }

        if (!tableExists("withdraw_requests")) {
            jdbcTemplate.execute("""
                CREATE TABLE withdraw_requests (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL,
                  coin_amount INT NOT NULL COMMENT '提现金币数',
                  base_amount DECIMAL(10,2) NOT NULL COMMENT '基础应付金额(整数元)',
                  pay_amount DECIMAL(10,2) NOT NULL COMMENT '实际应付金额(带唯一尾数,供Vmq精确匹配)',
                  order_id VARCHAR(64) NOT NULL UNIQUE COMMENT 'Vmq订单号',
                  qrcode_url VARCHAR(500) NOT NULL,
                  channel VARCHAR(16) NOT NULL,
                  status VARCHAR(16) NOT NULL DEFAULT 'pending' COMMENT 'pending/paid/failed/cancelled',
                  notifier_userid VARCHAR(128) NULL COMMENT '通知人企业微信userid快照',
                  vmq_order_created TINYINT NOT NULL DEFAULT 0 COMMENT '是否成功在Vmq建单',
                  vmq_order_id VARCHAR(64) NULL COMMENT 'Vmq云端订单号(getOrder/closeOrder用)',
                  vmq_really_price DECIMAL(10,2) NULL COMMENT 'Vmq实际应付金额(金额被云端偏移时以此为准)',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  expire_at DATETIME NOT NULL COMMENT 'created_at + 超时小时数',
                  paid_at DATETIME NULL,
                  fail_reason VARCHAR(255) NULL,
                  INDEX idx_status_expire (status, expire_at),
                  INDEX idx_user (user_id)
                ) COMMENT '提现申请'
                """);
            log.info("数据库升级：创建 withdraw_requests 表");
        }
        if (!columnExists("withdraw_requests", "vmq_order_id")) {
            jdbcTemplate.execute("ALTER TABLE withdraw_requests ADD COLUMN vmq_order_id VARCHAR(64) NULL COMMENT 'Vmq云端订单号(getOrder/closeOrder用)'");
            log.info("数据库升级：withdraw_requests 增加 vmq_order_id");
        }
        if (!columnExists("withdraw_requests", "vmq_really_price")) {
            jdbcTemplate.execute("ALTER TABLE withdraw_requests ADD COLUMN vmq_really_price DECIMAL(10,2) NULL COMMENT 'Vmq实际应付金额(金额被云端偏移时以此为准)'");
            log.info("数据库升级：withdraw_requests 增加 vmq_really_price");
        }
    }

    /** Android 通知监听设备及到账事件。设备密钥只在注册时返回，数据库仅保存摘要。 */
    private void createPaymentMonitorTables() {
        if (!tableExists("payment_monitor_devices")) {
            jdbcTemplate.execute("""
                CREATE TABLE payment_monitor_devices (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  device_id VARCHAR(128) NOT NULL UNIQUE,
                  user_id INT NOT NULL,
                  device_name VARCHAR(128) NULL,
                  secret_hash CHAR(64) NOT NULL,
                  enabled TINYINT NOT NULL DEFAULT 1,
                  last_seen_at DATETIME NULL,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                  INDEX idx_monitor_user (user_id)
                ) COMMENT 'Android 到账通知监听设备'
                """);
        }
        if (!tableExists("payment_monitor_events")) {
            jdbcTemplate.execute("""
                CREATE TABLE payment_monitor_events (
                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                  event_id VARCHAR(128) NOT NULL UNIQUE,
                  device_id VARCHAR(128) NOT NULL,
                  user_id INT NOT NULL,
                  channel VARCHAR(16) NOT NULL,
                  amount DECIMAL(12,2) NOT NULL,
                  notification_time BIGINT NOT NULL,
                  status VARCHAR(24) NOT NULL,
                  matched_order_id VARCHAR(64) NULL,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  INDEX idx_monitor_event_user (user_id, created_at)
                ) COMMENT 'Android 到账通知上报事件'
                """);
        }
    }

    /**
     * 贷款功能：贷款主表 + 分期计划表 + 用户信用额度表。
     * <p>贷款配置（利率/期限/额度/罚息/惩罚期）走 app_settings 表，由 seedLoanSettings 初始化默认值，
     * 管理员通过 AdminLoanSettingController 调整。withdraw_coin_rate 复用提现配置。
     */
    private void createLoanTables() {
        if (!tableExists("loans")) {
            jdbcTemplate.execute("""
                CREATE TABLE loans (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  loan_no VARCHAR(64) NOT NULL UNIQUE COMMENT '业务单号 LN{userId}{ms},兼作Vmq订单号',
                  user_id INT NOT NULL,
                  principal DECIMAL(12,2) NOT NULL COMMENT '本金(元)',
                  weekly_rate DECIMAL(6,4) NOT NULL COMMENT '周利率快照(0.02=2%)',
                  term_days INT NOT NULL COMMENT '期限天数 7/14/30',
                  total_interest DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '总利息(元)',
                  total_repayable DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '应还总额(元)=本金+总利息',
                  pay_amount DECIMAL(12,2) NULL COMMENT '实际放款金额(带唯一尾数,供Vmq精确匹配)',
                  qrcode_url VARCHAR(500) NULL,
                  channel VARCHAR(16) NULL,
                  notifier_userid VARCHAR(128) NULL,
                  vmq_order_created TINYINT NOT NULL DEFAULT 0,
                  vmq_order_id VARCHAR(64) NULL COMMENT 'Vmq云端订单号(getOrder/closeOrder用)',
                  vmq_really_price DECIMAL(12,2) NULL COMMENT 'Vmq实际放款金额(金额被云端偏移时以此为准)',
                  status VARCHAR(16) NOT NULL DEFAULT 'pending' COMMENT 'pending待放款/active计息中/repaid已结清/overdue逾期/cancelled取消',
                  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  disburse_expire_at DATETIME NOT NULL COMMENT '放款超时时间(applied_at+loan_disburse_timeout_hours)',
                  disbursed_at DATETIME NULL COMMENT '放款到账时间(计息起点)',
                  due_date DATETIME NULL COMMENT '到期日(disbursed_at+term_days)',
                  first_overdue_at DATETIME NULL COMMENT '首次逾期时刻(结清算提现惩罚期用)',
                  repaid_at DATETIME NULL,
                  cancelled_at DATETIME NULL,
                  fail_reason VARCHAR(255) NULL,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                  INDEX idx_user (user_id),
                  INDEX idx_status (status),
                  INDEX idx_disburse_status_expire (status, disburse_expire_at),
                  INDEX idx_loan_no (loan_no)
                ) COMMENT '贷款主表(反向提现式借款)'
                """);
            log.info("数据库升级：创建 loans 表");
        }
        if (!columnExists("loans", "vmq_order_id")) {
            jdbcTemplate.execute("ALTER TABLE loans ADD COLUMN vmq_order_id VARCHAR(64) NULL COMMENT 'Vmq云端订单号(getOrder/closeOrder用)'");
            log.info("数据库升级：loans 增加 vmq_order_id");
        }
        if (!columnExists("loans", "vmq_really_price")) {
            jdbcTemplate.execute("ALTER TABLE loans ADD COLUMN vmq_really_price DECIMAL(12,2) NULL COMMENT 'Vmq实际放款金额(金额被云端偏移时以此为准)'");
            log.info("数据库升级：loans 增加 vmq_really_price");
        }

        if (!tableExists("loan_installments")) {
            jdbcTemplate.execute("""
                CREATE TABLE loan_installments (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  loan_id INT NOT NULL,
                  user_id INT NOT NULL,
                  installment_no INT NOT NULL COMMENT '期序号 1..N',
                  due_at DATETIME NOT NULL COMMENT '本期到期日',
                  principal_due DECIMAL(12,2) NOT NULL COMMENT '本期应还本金(元)',
                  interest_due DECIMAL(12,2) NOT NULL COMMENT '本期应还利息(元)',
                  penalty_due DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '累计罚息(元)',
                  rmb_total_due DECIMAL(12,2) NOT NULL COMMENT '本期应还总额(元)=本金+利息+罚息',
                  coin_amount INT NOT NULL COMMENT '本期应扣金币数=ceil(rmb_total_due*withdraw_coin_rate)',
                  paid_coin_amount INT NOT NULL DEFAULT 0,
                  status VARCHAR(16) NOT NULL DEFAULT 'pending' COMMENT 'pending/paid/overdue',
                  paid_at DATETIME NULL,
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_loan_installment (loan_id, installment_no),
                  INDEX idx_user_status_due (user_id, status, due_at),
                  INDEX idx_loan (loan_id)
                ) COMMENT '贷款分期计划'
                """);
            log.info("数据库升级：创建 loan_installments 表");
        }

        if (!tableExists("user_credit_limits")) {
            jdbcTemplate.execute("""
                CREATE TABLE user_credit_limits (
                  id INT AUTO_INCREMENT PRIMARY KEY,
                  user_id INT NOT NULL UNIQUE,
                  credit_limit DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '信用额度(元)',
                  used_limit DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '已用额度(元)=进行中贷款本金之和',
                  base_limit DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT '初始基础额度快照',
                  level INT NOT NULL DEFAULT 0 COMMENT '额度等级(按时还清一笔+1)',
                  withdraw_ban_until DATETIME NULL COMMENT '提现惩罚到期时间(逾期还清后限制提现至此时)',
                  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                  INDEX idx_user (user_id)
                ) COMMENT '用户信用额度'
                """);
            log.info("数据库升级：创建 user_credit_limits 表");
        }
    }

    private void seedLoanSettings() {
        seedAppSetting("loan_weekly_rate", "0.02", "贷款周利率(0.02=2%)");
        seedAppSetting("loan_terms", "7,14,30", "贷款期限选项(天,逗号分隔)");
        seedAppSetting("loan_initial_credit_limit", "100", "初始信用额度(元)");
        seedAppSetting("loan_credit_increase_rate", "0.2", "按时还清一笔按借款本金比例提额(0.2=20%,小数进一取整到元)");
        seedAppSetting("loan_overdue_credit_penalty", "30", "逾期额度降低(元)");
        seedAppSetting("loan_penalty_daily_rate", "0.005", "逾期日罚息率(0.005=0.5%/天,基于未还本金)");
        seedAppSetting("loan_disburse_timeout_hours", "24", "放款超时小时数(超时取消释放额度)");
        seedAppSetting("loan_max_credit_limit", "500", "信用额度上限(元)");
        seedAppSetting("loan_withdraw_ban_enabled", "1", "逾期还清后提现惩罚期开关(1=开)");
    }

    private void createAntiCheatTables() {
        if (!tableExists("anti_cheat_sessions")) {
            jdbcTemplate.execute("""
                CREATE TABLE anti_cheat_sessions (
                  session_id VARCHAR(36) PRIMARY KEY,
                  user_id BIGINT NOT NULL,
                  subject VARCHAR(20) NOT NULL,
                  point_id BIGINT NOT NULL,
                  max_violations INT NOT NULL DEFAULT 3,
                  violation_count INT NOT NULL DEFAULT 0,
                  status VARCHAR(16) NOT NULL DEFAULT 'active',
                  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  completed_at DATETIME NULL,
                  expires_at DATETIME NOT NULL,
                  INDEX idx_anti_cheat_user_status (user_id, status),
                  INDEX idx_anti_cheat_expire (expires_at)
                ) COMMENT '四科闯关防作弊会话'
                """);
        }
        if (!tableExists("anti_cheat_events")) {
            jdbcTemplate.execute("""
                CREATE TABLE anti_cheat_events (
                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                  event_id VARCHAR(36) NOT NULL UNIQUE,
                  session_id VARCHAR(36) NOT NULL,
                  user_id BIGINT NOT NULL,
                  event_type VARCHAR(32) NOT NULL,
                  client_occurred_at DATETIME NULL,
                  received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  violation_number INT NOT NULL,
                  action_taken VARCHAR(16) NOT NULL,
                  proctor_snapshot VARCHAR(1000) NULL,
                  notification_status VARCHAR(16) NOT NULL DEFAULT 'pending',
                  INDEX idx_anti_cheat_event_session (session_id),
                  INDEX idx_anti_cheat_event_user_time (user_id, received_at)
                ) COMMENT '防作弊违规审计事件'
                """);
        }
        if (!tableExists("anti_cheat_proctors")) {
            jdbcTemplate.execute("""
                CREATE TABLE anti_cheat_proctors (
                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                  student_user_id BIGINT NOT NULL,
                  proctor_wecom_userid VARCHAR(128) NOT NULL,
                  created_by BIGINT NULL,
                  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  UNIQUE KEY uk_anti_cheat_student_proctor (student_user_id, proctor_wecom_userid),
                  INDEX idx_anti_cheat_proctor_student (student_user_id)
                ) COMMENT '学生防作弊监考人绑定'
                """);
        }
        if (!tableExists("anti_cheat_speech_results")) {
            jdbcTemplate.execute("""
                CREATE TABLE anti_cheat_speech_results (
                  speech_result_id VARCHAR(36) PRIMARY KEY,
                  session_id VARCHAR(36) NOT NULL,
                  user_id BIGINT NOT NULL,
                  transcript MEDIUMTEXT NOT NULL,
                  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                  INDEX idx_anti_cheat_speech_session (session_id)
                ) COMMENT '受保护语音识别结果'
                """);
        }
    }

    private void seedAppSetting(String key, String value, String desc) {
        try {
            jdbcTemplate.queryForObject(
                "SELECT 1 FROM app_settings WHERE setting_key = ?", Integer.class, key);
        } catch (EmptyResultDataAccessException e) {
            jdbcTemplate.update(
                "INSERT INTO app_settings (setting_key, setting_value, description, updated_at) VALUES (?, ?, ?, NOW())",
                key, value, desc);
            log.info("数据库升级：插入 app_settings 默认配置 {} = '{}'", key, value);
        }
    }
}
