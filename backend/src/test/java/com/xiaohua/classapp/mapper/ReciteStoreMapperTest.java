package com.xiaohua.classapp.mapper;

import com.xiaohua.classapp.entity.ReciteRecord;
import org.apache.ibatis.mapping.Environment;
import org.apache.ibatis.session.Configuration;
import org.apache.ibatis.session.SqlSession;
import org.apache.ibatis.session.SqlSessionFactoryBuilder;
import org.apache.ibatis.transaction.jdbc.JdbcTransactionFactory;
import org.h2.jdbcx.JdbcDataSource;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.support.EncodedResource;
import org.springframework.jdbc.datasource.init.ScriptUtils;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

/**
 * insertRecord 的自增 id 回填依赖真实 JDBC 生成键行为，mock 测不到，
 * 这里用内存 H2 走一遍 MyBatis 真实执行路径（表结构见 schema-recite.sql）。
 */
class ReciteStoreMapperTest {

    /** 与 schema-recite.sql 及 ReciteSubject.HISTORY.recordTable() 对应的固定表名 */
    private static final String RECORD_TABLE = "history_recite_records";

    private SqlSession session;
    private ReciteStoreMapper mapper;

    @BeforeEach
    void setUp() throws Exception {
        JdbcDataSource dataSource = new JdbcDataSource();
        // MODE=MySQL 兼容 AUTO_INCREMENT 写法；每个测试实例独立的内存库
        dataSource.setURL("jdbc:h2:mem:recite_mapper_" + UUID.randomUUID() + ";MODE=MySQL;DB_CLOSE_DELAY=-1");

        Configuration configuration = new Configuration(
                new Environment("test", new JdbcTransactionFactory(), dataSource));
        configuration.addMapper(ReciteStoreMapper.class);
        session = new SqlSessionFactoryBuilder().build(configuration).openSession();
        mapper = session.getMapper(ReciteStoreMapper.class);

        ScriptUtils.executeSqlScript(session.getConnection(),
                new EncodedResource(new ClassPathResource("schema-recite.sql"), StandardCharsets.UTF_8));
    }

    @AfterEach
    void tearDown() {
        session.close();
    }

    @Test
    void insertRecordBackfillsGeneratedId() {
        ReciteRecord record = newRecord();

        assertEquals(1, mapper.insertRecord(RECORD_TABLE, record));
        assertNotNull(record.getId(), "insert 后必须回填自增 id（keyProperty=record.id）");
    }

    @Test
    void backfilledIdLetsImmediateUpdateHitRow() {
        // complete() 首次建档后立刻按 id 更新 stage/due_date：
        // id 未回填时这条 UPDATE 静默命中 0 行，首次通过记录丢失
        ReciteRecord record = newRecord();
        mapper.insertRecord(RECORD_TABLE, record);

        record.setStage(1);
        record.setDueDate(LocalDate.now().plusDays(1));
        assertEquals(1, mapper.updateRecordById(RECORD_TABLE, record));
    }

    private ReciteRecord newRecord() {
        ReciteRecord record = new ReciteRecord();
        record.setUserId(1L);
        record.setPointId(101L);
        record.setStatus("learning");
        record.setStage(0);
        record.setFirstLearnDate(LocalDate.now());
        record.setLastReviewDate(LocalDate.now());
        record.setDueDate(LocalDate.now());
        record.setReviewCount(0);
        record.setLastAccuracy(0.85);
        record.setLastCoinDate(LocalDate.now());
        return record;
    }
}
