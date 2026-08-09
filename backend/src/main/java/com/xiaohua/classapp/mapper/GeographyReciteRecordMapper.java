package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.GeographyReciteRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;
import java.util.List;

@Mapper
public interface GeographyReciteRecordMapper extends BaseMapper<GeographyReciteRecord> {

    /** 到期复习列表：已掌握(stage>0)、learning 且 due_date <= 今天，按 due_date 升序。
     *  stage=0（新学未掌握）不进复习池，仍留在「今日新学」。 */
    @Select("SELECT * FROM geography_recite_records WHERE user_id = #{userId} " +
            "AND status = 'learning' AND stage > 0 AND due_date <= #{today} ORDER BY due_date, id")
    List<GeographyReciteRecord> selectDueList(@Param("userId") Long userId, @Param("today") LocalDate today);

    @Select("SELECT * FROM geography_recite_records WHERE user_id = #{userId} AND point_id = #{pointId}")
    GeographyReciteRecord selectByUserPoint(@Param("userId") Long userId, @Param("pointId") Long pointId);

    @Select("SELECT COUNT(*) FROM geography_recite_records WHERE user_id = #{userId} AND status = 'graduated'")
    int countGraduated(@Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM geography_recite_records WHERE user_id = #{userId} AND status = 'learning'")
    int countLearning(@Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM geography_recite_records WHERE user_id = #{userId} AND first_learn_date = #{today}")
    int countLearnedToday(@Param("userId") Long userId, @Param("today") LocalDate today);

    @Select("SELECT COUNT(*) FROM geography_recite_records WHERE user_id = #{userId} " +
            "AND first_learn_date <> #{today} AND last_review_date = #{today}")
    int countReviewedToday(@Param("userId") Long userId, @Param("today") LocalDate today);
}
