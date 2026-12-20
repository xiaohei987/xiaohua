package com.xiaohua.classapp.service.impl;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class TaskServiceImplSubjectTest {
    @Test
    void dailyMainlineCyclesChineseMathEnglish() {
        LocalDate day = LocalDate.of(2026, 9, 7);
        String first = TaskServiceImpl.pickDailyLessonSubject(day);
        String second = TaskServiceImpl.pickDailyLessonSubject(day.plusDays(1));
        String third = TaskServiceImpl.pickDailyLessonSubject(day.plusDays(2));
        String fourth = TaskServiceImpl.pickDailyLessonSubject(day.plusDays(3));
        assertEquals("chinese", first);
        assertEquals("math", second);
        assertEquals("english", third);
        assertEquals(first, fourth);
    }

    @Test
    void explicitEventSubjectCannotAdvanceAnotherSubjectsTask() {
        assertTrue(TaskServiceImpl.lessonSubjectMatches("english", "english", null));
        assertFalse(TaskServiceImpl.lessonSubjectMatches("english", "math", null));
        assertTrue(TaskServiceImpl.lessonSubjectMatches("chinese", null, "chinese"));
        assertFalse(TaskServiceImpl.lessonSubjectMatches("chinese", null, null));
    }
}
