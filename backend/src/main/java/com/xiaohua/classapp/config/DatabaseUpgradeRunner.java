package com.xiaohua.classapp.config;

import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;

/**
 * 数据库自动升级：启动时检查并添加缺失的字段
 */
@Slf4j
@Component
public class DatabaseUpgradeRunner implements CommandLineRunner {

    private final JdbcTemplate jdbcTemplate;

    public DatabaseUpgradeRunner(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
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
            upgradeUserBankAccounts();
            upgradeTaskEventsEventType();
            upgradeMathVideoTables();
            upgradeMathVideoGrade();
            createHistoryReciteTables();
            seedRecitePointsIfEmpty("history_recite_points", "db/seed/history_recite_points_seed.sql");
            upgradeHistoryReciteFirstLearnDateNullable();
            createPoliticsReciteTables();
            seedRecitePointsIfEmpty("politics_recite_points", "db/seed/politics_recite_points_seed.sql");
            createBiologyReciteTables();
            seedRecitePointsIfEmpty("biology_recite_points", "db/seed/biology_recite_points_seed.sql");
            createGeographyReciteTables();
            seedRecitePointsIfEmpty("geography_recite_points", "db/seed/geography_recite_points_seed.sql");
            upgradeChatConversationsAddLanguage();
            upgradeTaskSystemV2();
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
        // 初始化配置（幂等）
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'history_recite_daily_new'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('history_recite_daily_new', '1', '历史背诵每日新学量')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'history_recite_reward'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('history_recite_reward', '5', '历史背诵达标奖励')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'history_recite_fill_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('history_recite_fill_threshold', '100', '历史背诵填空达标正确率阈值(%)')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'history_recite_dictation_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('history_recite_dictation_threshold', '100', '历史背诵默写达标正确率阈值(%)')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'history_recite_recite_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('history_recite_recite_threshold', '70', '历史背诵背诵达标正确率阈值(%)')");
        }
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
     * 与历史背诵同构，独立表/配置；调度算法复用 HistoryReciteSchedule。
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
        // 初始化配置（幂等）
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'politics_recite_daily_new'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('politics_recite_daily_new', '1', '政治背诵每日新学量')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'politics_recite_reward'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('politics_recite_reward', '5', '政治背诵达标奖励')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'politics_recite_fill_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('politics_recite_fill_threshold', '100', '政治背诵填空达标正确率阈值(%)')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'politics_recite_dictation_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('politics_recite_dictation_threshold', '100', '政治背诵默写达标正确率阈值(%)')");
        }
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = 'politics_recite_recite_threshold'", Integer.class) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('politics_recite_recite_threshold', '70', '政治背诵背诵达标正确率阈值(%)')");
        }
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
        // 初始化配置（幂等）
        seedCoinSetting("biology_recite_daily_new", "1", "生物背诵每日新学量");
        seedCoinSetting("biology_recite_reward", "5", "生物背诵达标奖励");
        seedCoinSetting("biology_recite_fill_threshold", "100", "生物背诵填空达标正确率阈值(%)");
        seedCoinSetting("biology_recite_dictation_threshold", "100", "生物背诵默写达标正确率阈值(%)");
        seedCoinSetting("biology_recite_recite_threshold", "70", "生物背诵背诵达标正确率阈值(%)");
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
        // 初始化配置（幂等）
        seedCoinSetting("geography_recite_daily_new", "1", "地理背诵每日新学量");
        seedCoinSetting("geography_recite_reward", "5", "地理背诵达标奖励");
        seedCoinSetting("geography_recite_fill_threshold", "100", "地理背诵填空达标正确率阈值(%)");
        seedCoinSetting("geography_recite_dictation_threshold", "100", "地理背诵默写达标正确率阈值(%)");
        seedCoinSetting("geography_recite_recite_threshold", "70", "地理背诵背诵达标正确率阈值(%)");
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

    private void seedCoinSetting(String key, String value, String description) {
        if (jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM coin_settings WHERE setting_key = ?", Integer.class, key) == 0) {
            jdbcTemplate.execute("INSERT INTO coin_settings (setting_key, setting_value, description) VALUES ('" + key + "', '" + value + "', '" + description + "')");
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
        seedAppSetting("loan_credit_step", "20", "按时还清一笔额度提升(元)");
        seedAppSetting("loan_overdue_credit_penalty", "30", "逾期额度降低(元)");
        seedAppSetting("loan_penalty_daily_rate", "0.005", "逾期日罚息率(0.005=0.5%/天,基于未还本金)");
        seedAppSetting("loan_disburse_timeout_hours", "24", "放款超时小时数(超时取消释放额度)");
        seedAppSetting("loan_max_credit_limit", "500", "信用额度上限(元)");
        seedAppSetting("loan_withdraw_ban_enabled", "1", "逾期还清后提现惩罚期开关(1=开)");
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
