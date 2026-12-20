package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.PoemProgress;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface PoemProgressMapper extends BaseMapper<PoemProgress> {

    @Select("SELECT * FROM poem_progress WHERE user_id = #{userId} AND poem_id = #{poemId} AND type = #{type}")
    PoemProgress selectByUserPoemType(@Param("userId") Integer userId,
                                      @Param("poemId") String poemId,
                                      @Param("type") String type);

    @Select("SELECT * FROM poem_progress WHERE user_id = #{userId}")
    List<PoemProgress> selectByUserId(@Param("userId") Integer userId);

    @Select("SELECT COUNT(*) FROM poem_progress WHERE user_id = #{userId} AND type = #{type} AND accuracy >= 0.5")
    int countPassedByUserAndType(@Param("userId") Integer userId, @Param("type") String type);
}
