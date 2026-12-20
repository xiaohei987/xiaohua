package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.KnowledgePoint;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

@Mapper
public interface KnowledgePointMapper extends BaseMapper<KnowledgePoint> {

    @Select("SELECT * FROM knowledge_points WHERE book_id = #{bookId} ORDER BY lesson_order, point_order")
    List<KnowledgePoint> selectByBookId(@Param("bookId") String bookId);

    @Select("SELECT * FROM knowledge_points WHERE book_id = #{bookId} ORDER BY RAND() LIMIT 1")
    KnowledgePoint selectRandomByBookId(@Param("bookId") String bookId);

    /**
     * 各科目的知识点总数（point_id → book_id → subject_id）。
     * 直接数 knowledge_points 行数，不依赖 knowledge_books.total_points 字段。
     * 返回每行：{ subjectId, total }
     */
    @Select("SELECT b.subject_id AS subjectId, COUNT(*) AS total FROM knowledge_points p " +
            "JOIN knowledge_books b ON p.book_id = b.book_id GROUP BY b.subject_id")
    List<Map<String, Object>> countBySubject();
}
