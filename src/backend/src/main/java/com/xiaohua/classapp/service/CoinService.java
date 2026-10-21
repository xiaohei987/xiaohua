package com.xiaohua.classapp.service;

import java.util.Map;

public interface CoinService {
    /**
     * 增加金币（通用接口）
     * @return 增加后的余额
     */
    int addCoins(Integer userId, int amount, String sourceType, String sourceId, String description);

    /**
     * 消费金币
     * @return 消费后的余额
     */
    int deductCoins(Integer userId, int amount, String sourceType, String sourceId, String description);

    /** 查询余额 */
    int getBalance(Integer userId);

    /** 检查是否已发放过某种奖励 */
    boolean hasReward(Integer userId, String sourceType, String sourceId);

    /** 查询交易记录 */
    Map<String, Object> getTransactions(Integer userId, int page, int size);

    /**
     * 直接设置金币余额（管理员用）
     * @return 设置后的余额
     */
    int setCoins(Integer userId, int amount, String description);
}
