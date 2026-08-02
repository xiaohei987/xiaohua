package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.HistoryRecitePoint;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface HistoryRecitePointMapper extends BaseMapper<HistoryRecitePoint> {

    /** 该用户无进度的知识点，按 seq 顺序取前 N 条作为新学列表 */
    @Select("SELECT * FROM history_recite_points WHERE id NOT IN " +
            "(SELECT point_id FROM history_recite_records WHERE user_id = #{userId}) " +
            "ORDER BY seq LIMIT #{limit}")
    List<HistoryRecitePoint> selectNewForUser(@Param("userId") Long userId, @Param("limit") int limit);

    @Select("SELECT COUNT(*) FROM history_recite_points")
    int countTotal();
}
