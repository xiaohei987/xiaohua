package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.KnowledgePoint;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface KnowledgePointMapper extends BaseMapper<KnowledgePoint> {

    @Select("SELECT * FROM knowledge_points WHERE book_id = #{bookId} ORDER BY lesson_order, point_order")
    List<KnowledgePoint> selectByBookId(@Param("bookId") String bookId);

    @Select("SELECT * FROM knowledge_points WHERE book_id = #{bookId} ORDER BY RAND() LIMIT 1")
    KnowledgePoint selectRandomByBookId(@Param("bookId") String bookId);
}
