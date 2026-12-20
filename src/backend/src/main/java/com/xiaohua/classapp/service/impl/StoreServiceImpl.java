package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ActiveEffect;
import com.xiaohua.classapp.entity.UserItem;
import com.xiaohua.classapp.mapper.ActiveEffectMapper;
import com.xiaohua.classapp.mapper.UserItemMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.StoreService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class StoreServiceImpl implements StoreService {

    private final CoinService coinService;
    private final UserItemMapper userItemMapper;
    private final ActiveEffectMapper activeEffectMapper;
    private final AppSettingService appSettingService;

    // 道具定义（固定信息）
    private static final Map<String, StoreItemDef> ITEM_DEFS = Map.of(
        "hint_pack", new StoreItemDef("提示道具包", "练习时获取提示", "store_hint_pack_price", "store_hint_pack_quantity")
    );

    @Override
    @Transactional
    public Map<String, Object> purchase(Integer userId, String itemId, int quantity) {
        if ("double_coins_1h".equals(itemId)) {
            return purchaseDoubleCoins(userId, quantity);
        }

        StoreItemDef item = ITEM_DEFS.get(itemId);
        if (item == null) {
            throw new BusinessException(400, "商品不存在");
        }
        if (quantity <= 0) {
            throw new BusinessException(400, "兑换数量必须大于0");
        }
        // 上限校验：超大 quantity 会让 int 乘法溢出成小正数（花 40 币买 21 亿张卡）
        if (quantity > 1000) {
            throw new BusinessException(400, "单次兑换数量不能超过1000");
        }

        int price = getIntSetting(item.priceKey, 20);
        int perPack = getIntSetting(item.quantityKey, 5);
        int totalQuantity = perPack * quantity;
        int totalCost = price * quantity;

        coinService.deductCoins(userId, totalCost, "store_purchase", itemId,
                "购买「" + item.name + "」x" + quantity + "（" + totalQuantity + "张），花费 " + totalCost + " 金币");

        LambdaQueryWrapper<UserItem> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(UserItem::getUserId, userId).eq(UserItem::getItemId, itemId);
        UserItem userItem = userItemMapper.selectOne(wrapper);
        if (userItem == null) {
            userItem = new UserItem();
            userItem.setUserId(userId);
            userItem.setItemId(itemId);
            userItem.setQuantity(totalQuantity);
            userItemMapper.insert(userItem);
        } else {
            userItemMapper.addQuantity(userId, itemId, totalQuantity);
        }

        log.info("购买道具: userId={}, itemId={}, quantity={}, totalCards={}, cost={}", userId, itemId, quantity, totalQuantity, totalCost);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("itemId", itemId);
        result.put("itemName", item.name);
        result.put("quantity", totalQuantity);
        result.put("totalCost", totalCost);
        return result;
    }

    @Override
    @Transactional
    public Map<String, Object> useItem(Integer userId, String itemId, int quantity) {
        if (quantity <= 0) {
            throw new BusinessException(400, "使用数量必须大于0");
        }

        LambdaQueryWrapper<UserItem> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(UserItem::getUserId, userId).eq(UserItem::getItemId, itemId);
        UserItem userItem = userItemMapper.selectOne(wrapper);
        if (userItem == null || userItem.getQuantity() < quantity) {
            throw new BusinessException(400, "道具数量不足");
        }

        int affected = userItemMapper.deductQuantity(userId, itemId, quantity);
        if (affected == 0) {
            throw new BusinessException(400, "道具数量不足");
        }

        log.info("使用道具: userId={}, itemId={}, quantity={}", userId, itemId, quantity);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("itemId", itemId);
        result.put("used", quantity);
        return result;
    }

    private Map<String, Object> purchaseDoubleCoins(Integer userId, int quantity) {
        if (quantity <= 0) {
            throw new BusinessException(400, "兑换数量必须大于0");
        }
        if (quantity > 1000) {
            throw new BusinessException(400, "单次兑换数量不能超过1000");
        }

        int price = getDoubleCoinsPrice();
        int totalCost = price * quantity;

        coinService.deductCoins(userId, totalCost, "store_purchase", "double_coins_1h",
                "购买「双倍金币卡」x" + quantity + "，花费 " + totalCost + " 金币");

        int durationMinutes = getDoubleCoinsDurationMinutes();
        for (int i = 0; i < quantity; i++) {
            activateDoubleCoins(userId, durationMinutes);
        }

        log.info("双倍金币卡激活: userId={}, quantity={}, cost={}, durationMin={}", userId, quantity, totalCost, durationMinutes);

        ActiveEffect active = activeEffectMapper.selectActive(userId, "double_coins");
        long remainingMinutes = 0;
        String expiresAt = "";
        if (active != null) {
            remainingMinutes = java.time.Duration.between(LocalDateTime.now(), active.getExpiresAt()).toMinutes();
            expiresAt = active.getExpiresAt().toString();
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("itemId", "double_coins_1h");
        result.put("itemName", "双倍金币卡");
        result.put("quantity", quantity);
        result.put("totalCost", totalCost);
        result.put("expiresAt", expiresAt);
        result.put("remainingMinutes", remainingMinutes);
        return result;
    }

    private void activateDoubleCoins(Integer userId, int durationMinutes) {
        ActiveEffect existing = activeEffectMapper.selectActive(userId, "double_coins");
        if (existing != null) {
            existing.setExpiresAt(existing.getExpiresAt().plusMinutes(durationMinutes));
            activeEffectMapper.updateById(existing);
        } else {
            activeEffectMapper.expireUserEffects(userId, "double_coins");
            ActiveEffect effect = new ActiveEffect();
            effect.setUserId(userId);
            effect.setEffectType("double_coins");
            effect.setStartedAt(LocalDateTime.now());
            effect.setExpiresAt(LocalDateTime.now().plusMinutes(durationMinutes));
            effect.setIsActive(1);
            activeEffectMapper.insert(effect);
        }
    }

    @Override
    public List<Map<String, Object>> getInventory(Integer userId) {
        LambdaQueryWrapper<UserItem> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(UserItem::getUserId, userId);
        List<UserItem> list = userItemMapper.selectList(wrapper);
        List<Map<String, Object>> result = new ArrayList<>();
        for (UserItem ui : list) {
            StoreItemDef def = ITEM_DEFS.get(ui.getItemId());
            Map<String, Object> map = new LinkedHashMap<>();
            map.put("itemId", ui.getItemId());
            map.put("name", def != null ? def.name : ui.getItemId());
            map.put("description", def != null ? def.description : "");
            map.put("quantity", ui.getQuantity());
            result.add(map);
        }
        return result;
    }

    @Override
    public List<Map<String, Object>> getActiveEffects(Integer userId) {
        activeEffectMapper.expireUserEffects(userId, "double_coins");

        LambdaQueryWrapper<ActiveEffect> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(ActiveEffect::getUserId, userId)
               .eq(ActiveEffect::getIsActive, 1)
               .gt(ActiveEffect::getExpiresAt, LocalDateTime.now());
        List<ActiveEffect> effects = activeEffectMapper.selectList(wrapper);

        List<Map<String, Object>> result = new ArrayList<>();
        for (ActiveEffect e : effects) {
            Map<String, Object> map = new LinkedHashMap<>();
            map.put("effectType", e.getEffectType());
            map.put("startedAt", e.getStartedAt().toString());
            map.put("expiresAt", e.getExpiresAt().toString());
            long remainingSeconds = java.time.Duration.between(LocalDateTime.now(), e.getExpiresAt()).getSeconds();
            map.put("remainingSeconds", Math.max(0, remainingSeconds));
            map.put("effectName", "double_coins".equals(e.getEffectType()) ? "双倍金币" : e.getEffectType());
            result.add(map);
        }
        return result;
    }

    private int getDoubleCoinsPrice() {
        return getIntSetting("store_double_coins_price", 50);
    }

    private int getDoubleCoinsDurationMinutes() {
        return getIntSetting("store_double_coins_duration_minutes", 60);
    }

    private int getIntSetting(String key, int defaultVal) {
        String val = appSettingService.getString(key, String.valueOf(defaultVal));
        try {
            return Integer.parseInt(val);
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private record StoreItemDef(String name, String description, String priceKey, String quantityKey) {}
}
