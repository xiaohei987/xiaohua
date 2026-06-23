package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.MathCalcProblem;

import java.util.List;
import java.util.Map;

public interface MathCalcService {

    List<Map<String, Object>> getGradeSemesters();

    List<MathCalcProblem> getProblems(String gradeSemester);
}
