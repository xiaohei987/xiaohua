package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.entity.MathCalcProblem;
import com.xiaohua.classapp.mapper.MathCalcProblemMapper;
import com.xiaohua.classapp.service.MathCalcService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class MathCalcServiceImpl implements MathCalcService {

    private final MathCalcProblemMapper mathCalcProblemMapper;

    @Override
    public List<Map<String, Object>> getGradeSemesters() {
        // 使用 SQL COUNT 分组查询，避免全表加载
        List<Map<String, Object>> counts = mathCalcProblemMapper.countByGradeSemester();
        Map<String, Long> countMap = counts.stream()
            .collect(Collectors.toMap(
                m -> (String) m.get("gradeSemester"),
                m -> ((Number) m.get("cnt")).longValue()));

        List<Map<String, Object>> result = new ArrayList<>();
        String[][] grades = {
            {"7a", "七年级上册", "true"},
            {"7b", "七年级下册", "true"},
            {"8a", "八年级上册", "false"},
            {"8b", "八年级下册", "false"},
            {"9a", "九年级上册", "false"},
            {"9b", "九年级下册", "false"},
        };
        for (String[] g : grades) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("gradeSemester", g[0]);
            item.put("displayName", g[1]);
            boolean available = Boolean.parseBoolean(g[2]);
            item.put("isAvailable", available);
            item.put("comingSoonText", available ? null : "暂未开放");
            item.put("problemCount", countMap.getOrDefault(g[0], 0L));
            result.add(item);
        }
        return result;
    }

    @Override
    public List<MathCalcProblem> getProblems(String gradeSemester) {
        LambdaQueryWrapper<MathCalcProblem> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(MathCalcProblem::getGradeSemester, gradeSemester)
               .orderByAsc(MathCalcProblem::getProblemId);
        return mathCalcProblemMapper.selectList(wrapper);
    }
}
