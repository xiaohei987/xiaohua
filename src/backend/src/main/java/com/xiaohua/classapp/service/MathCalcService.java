package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.MathCalcProblem;

import java.util.List;
import java.util.Map;

public interface MathCalcService {

    List<Map<String, Object>> getGradeSemesters();

    List<MathCalcProblem> getProblems(String gradeSemester);

    /** 按年级（7/8/9）用 AI 实时生成 10 道计算题，不入库 */
    List<MathCalcProblem> generateProblems(String grade);
}
