package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserItem;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface UserItemMapper extends BaseMapper<UserItem> {

    @Update("UPDATE user_items SET quantity = quantity + #{delta}, updated_at = NOW() WHERE user_id = #{userId} AND item_id = #{itemId}")
    int addQuantity(@Param("userId") Integer userId, @Param("itemId") String itemId, @Param("delta") int delta);

    @Update("UPDATE user_items SET quantity = quantity - #{delta}, updated_at = NOW() WHERE user_id = #{userId} AND item_id = #{itemId} AND quantity >= #{delta}")
    int deductQuantity(@Param("userId") Integer userId, @Param("itemId") String itemId, @Param("delta") int delta);
}
