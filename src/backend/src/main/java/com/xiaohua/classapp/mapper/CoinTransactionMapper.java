package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.CoinTransaction;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface CoinTransactionMapper extends BaseMapper<CoinTransaction> {
}
