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
}
