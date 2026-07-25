package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.KnowledgeBook;
import com.xiaohua.classapp.entity.KnowledgePoint;
import com.xiaohua.classapp.entity.KnowledgeSubject;

import java.util.List;

public interface KnowledgeService {

    List<KnowledgeSubject> getSubjects();

    List<KnowledgeBook> getBooks(String subjectId, String gradeId);

    List<KnowledgePoint> getPoints(String bookId);

    KnowledgePoint getRandomPoint(String bookId);

    KnowledgePoint getPointDetail(String pointId);

    /** 随机抽 1 个该用户已通过（accuracy>=0.5）的知识点 pointId，无则返回 null */
    String getRandomPassedPointId(Integer userId, String mode);
}
