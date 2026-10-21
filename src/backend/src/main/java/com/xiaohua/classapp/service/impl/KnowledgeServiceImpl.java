package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.xiaohua.classapp.entity.KnowledgeBook;
import com.xiaohua.classapp.entity.KnowledgePoint;
import com.xiaohua.classapp.entity.KnowledgeSubject;
import com.xiaohua.classapp.mapper.KnowledgeBookMapper;
import com.xiaohua.classapp.mapper.KnowledgePointMapper;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.mapper.KnowledgeSubjectMapper;
import com.xiaohua.classapp.service.KnowledgeService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class KnowledgeServiceImpl implements KnowledgeService {

    private final KnowledgeSubjectMapper knowledgeSubjectMapper;
    private final KnowledgeBookMapper knowledgeBookMapper;
    private final KnowledgePointMapper knowledgePointMapper;
    private final KnowledgeReciteRecordMapper knowledgeReciteRecordMapper;

    @Override
    public List<KnowledgeSubject> getSubjects() {
        QueryWrapper<KnowledgeSubject> wrapper = new QueryWrapper<>();
        wrapper.orderByAsc("sort_order");
        return knowledgeSubjectMapper.selectList(wrapper);
    }

    @Override
    public List<KnowledgeBook> getBooks(String subjectId, String gradeId) {
        QueryWrapper<KnowledgeBook> wrapper = new QueryWrapper<>();
        wrapper.eq("subject_id", subjectId)
               .eq("grade_id", gradeId)
               .orderByAsc("semester");
        return knowledgeBookMapper.selectList(wrapper);
    }

    @Override
    public List<KnowledgePoint> getPoints(String bookId) {
        return knowledgePointMapper.selectByBookId(bookId);
    }

    @Override
    public KnowledgePoint getRandomPoint(String bookId) {
        return knowledgePointMapper.selectRandomByBookId(bookId);
    }

    @Override
    public KnowledgePoint getPointDetail(String pointId) {
        QueryWrapper<KnowledgePoint> wrapper = new QueryWrapper<>();
        wrapper.eq("point_id", pointId);
        return knowledgePointMapper.selectOne(wrapper);
    }

    @Override
    public String getRandomPassedPointId(Integer userId, String subjectId) {
        if (subjectId != null && !subjectId.isBlank()) {
            return knowledgeReciteRecordMapper.selectRandomPassedPointIdBySubject(userId, subjectId);
        }
        return knowledgeReciteRecordMapper.selectRandomPassedPointId(userId);
    }
}
