package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamQuestionImageCache;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ExamQuestionImageCacheMapper extends BaseMapper<ExamQuestionImageCache> {

    @Select("SELECT * FROM exam_question_image_cache WHERE cache_key = #{cacheKey} AND expires_at > NOW() LIMIT 1")
    ExamQuestionImageCache selectValidByCacheKey(String cacheKey);

    @Select("SELECT * FROM exam_question_image_cache WHERE expires_at <= NOW()")
    List<ExamQuestionImageCache> selectExpired();

    @Delete("DELETE FROM exam_question_image_cache WHERE id = #{id}")
    int deleteByIdValue(Long id);
}
