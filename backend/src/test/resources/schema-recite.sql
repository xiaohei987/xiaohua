-- ReciteStoreMapperTest 的最小表结构：仅覆盖 insertRecord / updateRecordById
-- 涉及的列（表名与 ReciteSubject.HISTORY.recordTable() 对应）
DROP TABLE IF EXISTS history_recite_records;
CREATE TABLE history_recite_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    point_id BIGINT,
    status VARCHAR(16),
    stage INT,
    first_learn_date DATE,
    last_review_date DATE,
    due_date DATE,
    review_count INT,
    last_accuracy DOUBLE,
    last_coin_date DATE
);
