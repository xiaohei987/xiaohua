package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserPracticeCoinRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;

@Mapper
public interface UserPracticeCoinRecordMapper extends BaseMapper<UserPracticeCoinRecord> {

    @Select("SELECT * FROM user_practice_coin_records WHERE user_id = #{userId} AND practice_type = #{practiceType} AND practice_date = #{date} LIMIT 1")
    UserPracticeCoinRecord selectByUserAndDate(@Param("userId") Integer userId, @Param("practiceType") String practiceType, @Param("date") LocalDate date);
}
