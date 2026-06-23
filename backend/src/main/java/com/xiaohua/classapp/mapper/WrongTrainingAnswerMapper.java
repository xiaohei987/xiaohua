package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.WrongTrainingAnswer;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;
import java.util.List;

@Mapper
public interface WrongTrainingAnswerMapper extends BaseMapper<WrongTrainingAnswer> {
    @Select("SELECT * FROM wrong_training_answers WHERE session_id = #{sessionId} ORDER BY question_order")
    List<WrongTrainingAnswer> selectBySessionId(String sessionId);
}
