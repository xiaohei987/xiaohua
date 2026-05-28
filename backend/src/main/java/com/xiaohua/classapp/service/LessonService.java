package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.Lesson;
import com.xiaohua.classapp.entity.Question;
import com.xiaohua.classapp.entity.Textbook;
import com.xiaohua.classapp.entity.Unit;

import java.util.List;

public interface LessonService {

    List<Textbook> getTextbooks(String gradeId, String subjectId);

    List<Unit> getUnits(String bookId);

    List<Lesson> getLessonsByUnit(String bookId, String unitId);

    List<Lesson> getLessonsByUnitId(String unitId);

    Lesson getLessonById(String lessonId);

    List<Question> getQuestionsByLesson(String lessonId);

    /** 批量获取课本完整信息（课本+单元+课文），解决前端 N+1 查询 */
    Textbook getTextbookDetail(String bookId);
}
