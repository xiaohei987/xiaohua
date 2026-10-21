package com.xiaohua.classapp.service;

import java.util.List;
import java.util.Map;

public interface StoreService {

    /** 兑换道具：扣除金币 + 增加道具/激活效果 */
    Map<String, Object> purchase(Integer userId, String itemId, int quantity);

    /** 获取用户背包 */
    List<Map<String, Object>> getInventory(Integer userId);

    /** 获取用户激活效果列表 */
    List<Map<String, Object>> getActiveEffects(Integer userId);

    /** 使用道具（消耗数量） */
    Map<String, Object> useItem(Integer userId, String itemId, int quantity);
}
