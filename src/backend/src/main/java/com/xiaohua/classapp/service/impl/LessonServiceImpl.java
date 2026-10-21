package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.entity.Lesson;
import com.xiaohua.classapp.entity.Question;
import com.xiaohua.classapp.entity.Textbook;
import com.xiaohua.classapp.entity.Unit;
import com.xiaohua.classapp.mapper.LessonMapper;
import com.xiaohua.classapp.mapper.QuestionMapper;
import com.xiaohua.classapp.mapper.TextbookMapper;
import com.xiaohua.classapp.mapper.UnitMapper;
import com.xiaohua.classapp.service.LessonService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class LessonServiceImpl implements LessonService {

    private final TextbookMapper textbookMapper;
    private final UnitMapper unitMapper;
    private final LessonMapper lessonMapper;
    private final QuestionMapper questionMapper;

    @Override
    public List<Textbook> getTextbooks(String gradeId, String subjectId) {
        LambdaQueryWrapper<Textbook> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Textbook::getGradeId, gradeId)
               .eq(Textbook::getSubjectId, subjectId)
               .orderByAsc(Textbook::getBookId);
        List<Textbook> books = textbookMapper.selectList(wrapper);
        // 批量查询课时数避免 N+1：一次 IN 查询后在 Java 中分组
        if (!books.isEmpty()) {
            List<String> bookIds = books.stream().map(Textbook::getBookId).toList();
            var lqw = new LambdaQueryWrapper<Lesson>();
            lqw.in(Lesson::getBookId, bookIds);
            Map<String, Long> countMap = lessonMapper.selectList(lqw).stream()
                .collect(Collectors.groupingBy(Lesson::getBookId, Collectors.counting()));
            for (Textbook book : books) {
                book.setLessonCount(countMap.getOrDefault(book.getBookId(), 0L).intValue());
            }
        }
        return books;
    }

    @Override
    public List<Unit> getUnits(String bookId) {
        LambdaQueryWrapper<Unit> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Unit::getBookId, bookId)
               .orderByAsc(Unit::getUnitOrder);
        return unitMapper.selectList(wrapper);
    }

    @Override
    public List<Lesson> getLessonsByUnit(String bookId, String unitId) {
        LambdaQueryWrapper<Lesson> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Lesson::getBookId, bookId)
               .eq(Lesson::getUnitId, unitId)
               .orderByAsc(Lesson::getLessonId);
        return lessonMapper.selectList(wrapper);
    }

    @Override
    public List<Lesson> getLessonsByUnitId(String unitId) {
        LambdaQueryWrapper<Lesson> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Lesson::getUnitId, unitId)
               .orderByAsc(Lesson::getLessonId);
        return lessonMapper.selectList(wrapper);
    }

    @Override
    public Lesson getLessonById(String lessonId) {
        LambdaQueryWrapper<Lesson> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Lesson::getLessonId, lessonId);
        return lessonMapper.selectOne(wrapper);
    }

    @Override
    public List<Question> getQuestionsByLesson(String lessonId) {
        LambdaQueryWrapper<Question> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Question::getLessonId, lessonId)
               .orderByAsc(Question::getQuestionId);
        return questionMapper.selectList(wrapper);
    }

    @Override
    public Textbook getTextbookDetail(String bookId) {
        // 查询课本
        LambdaQueryWrapper<Textbook> tw = new LambdaQueryWrapper<>();
        tw.eq(Textbook::getBookId, bookId);
        Textbook textbook = textbookMapper.selectOne(tw);
        if (textbook == null) return null;

        // 查询单元
        LambdaQueryWrapper<Unit> uw = new LambdaQueryWrapper<>();
        uw.eq(Unit::getBookId, bookId).orderByAsc(Unit::getUnitOrder);
        List<Unit> units = unitMapper.selectList(uw);

        // 批量查询所有课文（一次 SQL）
        List<String> unitIds = units.stream().map(Unit::getUnitId).toList();
        if (!unitIds.isEmpty()) {
            LambdaQueryWrapper<Lesson> lw = new LambdaQueryWrapper<>();
            lw.in(Lesson::getUnitId, unitIds)
              .eq(Lesson::getBookId, bookId)
              .orderByAsc(Lesson::getLessonId);
            List<Lesson> allLessons = lessonMapper.selectList(lw);

            // 按 unitId 分组
            Map<String, List<Lesson>> grouped = allLessons.stream()
                .collect(Collectors.groupingBy(Lesson::getUnitId));
            for (Unit unit : units) {
                unit.setLessons(grouped.getOrDefault(unit.getUnitId(), List.of()));
            }
        }

        textbook.setUnits(units);
        textbook.setLessonCount(
            units.stream().mapToInt(u -> u.getLessons().size()).sum());
        return textbook;
    }
}
