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

    /**
     * 按科目统计该用户已解锁（存在任意记录，不限 accuracy）的不同知识点数。
     * 解锁口径与 isAllKnowledgeUnlocked 一致。point_id → book_id → subject_id。
     */
    @Select("SELECT COUNT(DISTINCT r.point_id) FROM knowledge_recite_records r " +
            "JOIN knowledge_points p ON r.point_id = p.point_id " +
            "JOIN knowledge_books b ON p.book_id = b.book_id " +
            "WHERE r.user_id = #{userId} AND b.subject_id = #{subjectId}")
    int countDistinctByUserAndSubject(@Param("userId") Integer userId, @Param("subjectId") String subjectId);

    /**
     * 随机抽 1 个该用户已通过（accuracy>=0.5）的知识点 point_id（不分 mode），限定在指定科目内。
     * 口径与 countPassedByUser 完全一致（同表、同 accuracy 阈值、不分背/默），保证"派送了就抽得到"——
     * 派送门槛按"背+默合计通过数"判定，抽题也必须按"背+默合计通过池"抽，否则会出现
     * "默写通过≥10→派随机背诵任务→按 mode='recite' 抽题池空→误提示没通过"的口径不一致。
     * 供"随机知识点任务"科目绑定使用（描述写哪个科就进哪个科）。
     */
    @Select("SELECT DISTINCT r.point_id FROM knowledge_recite_records r "
            + "JOIN knowledge_points p ON r.point_id = p.point_id "
            + "JOIN knowledge_books b ON p.book_id = b.book_id "
            + "WHERE r.user_id = #{userId} AND r.accuracy >= 0.5 AND b.subject_id = #{subjectId} "
            + "ORDER BY RAND() LIMIT 1")
    String selectRandomPassedPointIdBySubject(@Param("userId") Integer userId, @Param("subjectId") String subjectId);

    /** 随机抽 1 个该用户已通过（accuracy>=0.5）的知识点 point_id（不分 mode），跨全部科目 */
    @Select("SELECT DISTINCT point_id FROM knowledge_recite_records "
            + "WHERE user_id = #{userId} AND accuracy >= 0.5 "
            + "ORDER BY RAND() LIMIT 1")
    String selectRandomPassedPointId(@Param("userId") Integer userId);

    /**
     * 该用户已通过（accuracy>=0.5）知识点所在科目（限定在知识点四科内）。
     * 用于"随机知识点任务"生成时从中随机选一科绑定，保证抽题在该科目内一定抽得到。
     */
    @Select("SELECT DISTINCT b.subject_id FROM knowledge_recite_records r "
            + "JOIN knowledge_points p ON r.point_id = p.point_id "
            + "JOIN knowledge_books b ON p.book_id = b.book_id "
            + "WHERE r.user_id = #{userId} AND r.accuracy >= 0.5 "
            + "AND b.subject_id IN ('history','geography','biology','politics')")
    List<String> selectPassedSubjects(@Param("userId") Integer userId);
}
