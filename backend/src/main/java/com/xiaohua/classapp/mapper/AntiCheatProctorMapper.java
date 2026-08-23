package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.AntiCheatProctor;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface AntiCheatProctorMapper extends BaseMapper<AntiCheatProctor> {
    @Select("SELECT * FROM anti_cheat_proctors WHERE student_user_id = #{userId} ORDER BY id")
    List<AntiCheatProctor> selectByStudentUserId(@Param("userId") Long userId);

    @Delete("DELETE FROM anti_cheat_proctors WHERE student_user_id = #{userId}")
    int deleteByStudentUserId(@Param("userId") Long userId);
}
