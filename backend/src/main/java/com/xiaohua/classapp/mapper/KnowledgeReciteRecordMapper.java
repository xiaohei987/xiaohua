package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.KnowledgeReciteRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface KnowledgeReciteRecordMapper extends BaseMapper<KnowledgeReciteRecord> {

    @Select("SELECT * FROM knowledge_recite_records WHERE user_id = #{userId} AND point_id = #{pointId} AND mode = #{mode}")
    KnowledgeReciteRecord selectByUserPointMode(@Param("userId") Integer userId, @Param("pointId") String pointId, @Param("mode") String mode);

    @Select("SELECT COUNT(DISTINCT point_id) FROM knowledge_recite_records WHERE user_id = #{userId}")
    int countDistinctByUser(@Param("userId") Integer userId);

    @Select("SELECT * FROM knowledge_recite_records WHERE user_id = #{userId}")
    List<KnowledgeReciteRecord> selectByUserId(@Param("userId") Integer userId);

    @Select("SELECT COUNT(DISTINCT point_id) FROM knowledge_recite_records WHERE user_id = #{userId} AND accuracy >= 0.5")
    int countPassedByUser(@Param("userId") Integer userId);
}
