package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamPaper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

@Mapper
public interface ExamPaperMapper extends BaseMapper<ExamPaper> {

    @Select("SELECT subject_id as subjectId, COUNT(*) as cnt FROM exam_papers " +
            "WHERE paper_type = 1 AND status = 1 GROUP BY subject_id")
    List<Map<String, Object>> countBySubject();

    @Select("SELECT grade_id as gradeId, semester, COUNT(*) as cnt FROM exam_papers " +
            "WHERE subject_id = #{subjectId} AND paper_type = 1 AND status = 1 " +
            "GROUP BY grade_id, semester")
    List<Map<String, Object>> countByGradeAndSemester(String subjectId);
}
