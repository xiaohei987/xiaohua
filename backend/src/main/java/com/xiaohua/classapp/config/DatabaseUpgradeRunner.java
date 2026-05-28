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
}
