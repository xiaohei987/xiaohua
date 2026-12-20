package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.WrongQuestion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;
import java.util.List;
import java.util.Map;

@Mapper
public interface WrongQuestionMapper extends BaseMapper<WrongQuestion> {
    @Select("SELECT subject_id, COUNT(*) as count FROM wrong_questions WHERE user_id = #{userId} GROUP BY subject_id")
    List<Map<String, Object>> selectStatsByUserId(Integer userId);

    @Select("SELECT COUNT(*) FROM wrong_questions WHERE user_id = #{userId}")
    int countByUserId(Integer userId);
}
