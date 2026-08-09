package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.GeographyRecitePoint;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface GeographyRecitePointMapper extends BaseMapper<GeographyRecitePoint> {

    /** 该用户无进度的知识点，按 seq 顺序取前 N 条作为新学列表 */
    @Select("SELECT * FROM geography_recite_points WHERE id NOT IN " +
            "(SELECT point_id FROM geography_recite_records WHERE user_id = #{userId}) " +
            "ORDER BY seq LIMIT #{limit}")
    List<GeographyRecitePoint> selectNewForUser(@Param("userId") Long userId, @Param("limit") int limit);

    /** 该用户「学了但还没掌握」的知识点（stage=0），继续留在今日新学，按 seq 升序 */
    @Select("SELECT p.* FROM geography_recite_points p " +
            "JOIN geography_recite_records r ON r.point_id = p.id AND r.user_id = #{userId} " +
            "WHERE r.status = 'learning' AND r.stage = 0 ORDER BY p.seq")
    List<GeographyRecitePoint> selectUnfinishedNew(@Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM geography_recite_points")
    int countTotal();
}
