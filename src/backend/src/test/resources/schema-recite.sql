-- ReciteStoreMapperTest 的最小表结构：仅覆盖 insertRecord / updateRecordById
-- 涉及的列（表名与 ReciteSubject.HISTORY.recordTable() 对应）。
-- 列类型/约束对齐真实 DDL（uk_user_point 唯一键、NOT NULL、decimal 精度），
-- 仅省略 created_at/updated_at 等测试不涉及的列
DROP TABLE IF EXISTS history_recite_records;
CREATE TABLE history_recite_records (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    point_id BIGINT NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'learning',
    stage INT NOT NULL DEFAULT 1,
    first_learn_date DATE DEFAULT NULL,
    last_review_date DATE DEFAULT NULL,
    due_date DATE NOT NULL,
    review_count INT NOT NULL DEFAULT 0,
    last_accuracy DECIMAL(5,2) DEFAULT NULL,
    last_coin_date DATE DEFAULT NULL,
    CONSTRAINT uk_user_point UNIQUE (user_id, point_id)
);
