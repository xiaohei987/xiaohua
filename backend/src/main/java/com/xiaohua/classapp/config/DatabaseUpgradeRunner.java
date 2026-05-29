package com.xiaohua.classapp.config;

import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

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
            seedCheckinRewardSetting();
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
        try {
            String sql = "SELECT 1 FROM coin_settings WHERE setting_key = 'checkin_screenshot_reward'";
            jdbcTemplate.queryForObject(sql, Integer.class);
        } catch (EmptyResultDataAccessException e) {
            jdbcTemplate.execute(
                "INSERT INTO coin_settings (setting_key, setting_value, description, updated_at) " +
                "VALUES ('checkin_screenshot_reward', 3, '每日截图打卡奖励金币', NOW())");
            log.info("数据库升级：插入 checkin_screenshot_reward 默认配置（3 金币）");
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
}
