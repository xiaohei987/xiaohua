package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamQuestionImageCache;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Insert;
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

    /** 同 key 并发生成时后落库的一方覆盖旧记录，避免唯一键冲突报错 */
    @Insert("""
            INSERT INTO exam_question_image_cache
              (cache_key, question_id, question_hash, prompt_hash, model, image_path, mime_type, expires_at, created_at)
            VALUES
              (#{cacheKey}, #{questionId}, #{questionHash}, #{promptHash}, #{model}, #{imagePath}, #{mimeType}, #{expiresAt}, #{createdAt})
            ON DUPLICATE KEY UPDATE
              question_id = VALUES(question_id),
              image_path = VALUES(image_path),
              mime_type = VALUES(mime_type),
              expires_at = VALUES(expires_at)
            """)
    int upsert(ExamQuestionImageCache cache);
}
