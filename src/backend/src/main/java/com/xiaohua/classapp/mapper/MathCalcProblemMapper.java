package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.MathCalcProblem;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

@Mapper
public interface MathCalcProblemMapper extends BaseMapper<MathCalcProblem> {

    /** 按年级学期分组统计题目数量 */
    @Select("SELECT grade_semester AS gradeSemester, COUNT(*) AS cnt FROM math_calc_problems GROUP BY grade_semester")
    List<Map<String, Object>> countByGradeSemester();
}
