package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamUserAnswer;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ExamUserAnswerMapper extends BaseMapper<ExamUserAnswer> {

    @Select("SELECT * FROM exam_user_answers WHERE result_id = #{resultId}")
    List<ExamUserAnswer> selectByResultId(String resultId);
}
