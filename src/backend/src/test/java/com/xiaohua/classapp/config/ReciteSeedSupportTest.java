package com.xiaohua.classapp.config;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ReciteSeedSupportTest {

    private static final String SAMPLE_SQL = "INSERT IGNORE INTO `t` (`id`, `seq`, `chapter`, `title`, `content`,"
            + " `is_table`, `created_at`) VALUES "
            + "(1,1,'第一章','甲','1、第一行\\n（2）第二行{答案}',0,'2026-08-05 19:34:54'),"
            + "(2,2,'第一章','乙','含转义\\'单引号\\'与\\\\反斜杠',1,'2026-08-05 19:34:54'),"
            + "(3,3,'第二章','丙','内容三',0,'2026-08-05 19:35:00');";

    @Test
    void parseSeed_parsesFieldsAndEscapes() {
        List<ReciteSeedSupport.SeedRow> rows = ReciteSeedSupport.parseSeed(SAMPLE_SQL);
        assertEquals(3, rows.size());

        ReciteSeedSupport.SeedRow first = rows.get(0);
        assertEquals(1, first.seq());
        assertEquals("第一章", first.chapter());
        assertEquals("甲", first.title());
        assertEquals("1、第一行\n（2）第二行{答案}", first.content());
        assertFalse(first.table());
        assertEquals("2026-08-05 19:34:54", first.createdAt());

        ReciteSeedSupport.SeedRow second = rows.get(1);
        assertTrue(second.table());
        // MySQL 语义：\' → '，\\ → \，\n → 换行
        assertEquals("含转义'单引号'与\\反斜杠", second.content());
    }

    @Test
    void parseSeed_rejectsMissingValues() {
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSeedSupport.parseSeed("INSERT INTO `t` SELECT 1"));
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSeedSupport.parseSeed("INSERT INTO `t` VALUES (1,1,'a');"));
    }

    @Test
    void plan_allKeepWhenContentsIdentical() {
        List<ReciteSeedSupport.SeedRow> seeds = ReciteSeedSupport.parseSeed(SAMPLE_SQL);
        List<ReciteSeedSupport.Op> plan = ReciteSeedSupport.plan(seeds,
                List.of("1、第一行\n（2）第二行{答案}", "含转义'单引号'与\\反斜杠", "内容三"));
        assertEquals(3, plan.size());
        plan.forEach(op -> assertEquals(ReciteSeedSupport.OpType.KEEP, op.type()));
    }

    @Test
    void plan_detectsSplitByNormalizedConcatenation() {
        List<ReciteSeedSupport.SeedRow> seeds = ReciteSeedSupport.parseSeed(SAMPLE_SQL);
        ReciteSeedSupport.SeedRow split1 = new ReciteSeedSupport.SeedRow(1, "第一章", "甲——上",
                "1、第一行", false, "2026-08-05 19:34:54");
        ReciteSeedSupport.SeedRow split2 = new ReciteSeedSupport.SeedRow(2, "第一章", "甲——下",
                "\n（2）第二行{答案}", false, "2026-08-05 19:34:54");
        List<ReciteSeedSupport.SeedRow> newSeeds = List.of(split1, split2,
                seeds.get(1), seeds.get(2));

        List<ReciteSeedSupport.Op> plan = ReciteSeedSupport.plan(newSeeds,
                List.of("1、第一行\n（2）第二行{答案}", "含转义'单引号'与\\反斜杠", "内容三"));

        assertEquals(3, plan.size());
        assertEquals(ReciteSeedSupport.OpType.SPLIT, plan.get(0).type());
        assertEquals(0, plan.get(0).dbIndex());
        assertEquals(0, plan.get(0).seedFrom());
        assertEquals(1, plan.get(0).seedTo());
        assertEquals(ReciteSeedSupport.OpType.KEEP, plan.get(1).type());
        assertEquals(ReciteSeedSupport.OpType.KEEP, plan.get(2).type());
    }

    @Test
    void plan_appendsInsertTailForExtraSeeds() {
        List<ReciteSeedSupport.SeedRow> seeds = ReciteSeedSupport.parseSeed(SAMPLE_SQL);
        ReciteSeedSupport.SeedRow extra = new ReciteSeedSupport.SeedRow(4, "第二章", "丁", "新增内容", false, "");
        List<ReciteSeedSupport.Op> plan = ReciteSeedSupport.plan(
                List.of(seeds.get(0), seeds.get(1), seeds.get(2), extra),
                List.of("1、第一行\n（2）第二行{答案}", "含转义'单引号'与\\反斜杠", "内容三"));
        ReciteSeedSupport.Op tail = plan.get(plan.size() - 1);
        assertEquals(ReciteSeedSupport.OpType.INSERT_TAIL, tail.type());
        assertEquals(-1, tail.dbIndex());
        assertEquals(3, tail.seedFrom());
        assertEquals(3, tail.seedTo());
    }

    @Test
    void plan_throwsOnMismatchInsteadOfGuessing() {
        List<ReciteSeedSupport.SeedRow> seeds = ReciteSeedSupport.parseSeed(SAMPLE_SQL);
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSeedSupport.plan(seeds, List.of("完全对不上的内容")));
        // DB 行比种子还多且内容对不上 → 必须抛异常而不是误删
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSeedSupport.plan(seeds.subList(0, 2),
                        List.of("1、第一行\n（2）第二行{答案}", "含转义'单引号'与\\反斜杠", "内容三")));
    }

    @Test
    void normalize_stripsNewlines() {
        assertEquals("abc", ReciteSeedSupport.normalize("a\nb\nc"));
    }
}
