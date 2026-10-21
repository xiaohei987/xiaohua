package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamRandomPaper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface ExamRandomPaperMapper extends BaseMapper<ExamRandomPaper> {

    @Select("SELECT * FROM exam_random_papers WHERE random_paper_id = #{randomPaperId}")
    ExamRandomPaper selectByRandomPaperId(String randomPaperId);
}
