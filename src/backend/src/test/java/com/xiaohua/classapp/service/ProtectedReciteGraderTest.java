package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ProtectedReciteGraderTest {
    private final ProtectedReciteGrader grader = new ProtectedReciteGrader();

    @Test
    void gradesFillReciteAndDictationFromRawEvidence() {
        var scores = grader.grade(
                "中国位于{亚洲}东部\n首都是{北京}",
                false,
                List.of("亚洲", "北景"),
                "中国位于亚洲东部首都是北京",
                List.of("中国位于亚洲东部", "首都是北京"));

        assertEquals(50.0, scores.fillAccuracy(), 0.001);
        assertEquals(100.0, scores.reciteAccuracy(), 0.001);
        assertEquals(100.0, scores.dictationAccuracy(), 0.001);
    }

    @Test
    void recitationAllowsHomophonesAndTableSkipsSpeechAndDictation() {
        var homophone = grader.grade("答案是{四}", false,
                List.of("四"), "答案是寺", List.of("答案是四"));
        assertEquals(100.0, homophone.reciteAccuracy(), 0.001);

        var table = grader.grade("地区|{特点}", true,
                List.of("特点"), "", List.of());
        assertEquals(100.0, table.fillAccuracy(), 0.001);
        assertEquals(100.0, table.reciteAccuracy(), 0.001);
        assertEquals(100.0, table.dictationAccuracy(), 0.001);
    }
}
