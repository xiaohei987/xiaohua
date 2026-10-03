package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.ExamHistoryItemVO;
import com.xiaohua.classapp.dto.SubmitAnswerRequest;
import com.xiaohua.classapp.entity.ExamPaper;
import com.xiaohua.classapp.entity.ExamUserResult;

import java.util.List;
import java.util.Map;

public interface ExamService {

    List<Map<String, Object>> getSubjectsWithCount();

    List<ExamPaper> getPapersBySubject(String subjectId, String gradeId, String semester);

    Map<String, Object> getPaperDetail(String paperId);

    ExamUserResult startExam(Integer userId, String paperId);

    Map<String, Object> submitAnswer(Integer userId, SubmitAnswerRequest request);

    ExamUserResult finishExam(Integer userId, String resultId);

    List<ExamHistoryItemVO> getUserExamHistory(Integer userId);

    Map<String, Object> getExamResultDetail(Integer userId, String resultId);

    Map<String, Object> getOngoingExam(Integer userId);

    List<Map<String, Object>> getResultAnswers(Integer userId, String resultId);

    void abandonOngoingExam(Integer userId);
}
