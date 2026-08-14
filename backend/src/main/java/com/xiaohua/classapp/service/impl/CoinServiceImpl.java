package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.CoinTransaction;
import com.xiaohua.classapp.entity.ActiveEffect;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.ActiveEffectMapper;
import com.xiaohua.classapp.mapper.CoinTransactionMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.CoinService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class CoinServiceImpl implements CoinService {

    private final UserMapper userMapper;
    private final CoinTransactionMapper coinTransactionMapper;
    private final ActiveEffectMapper activeEffectMapper;

    private static final java.util.Set<String> NON_REWARD_SOURCES = java.util.Set.of(
            "store_purchase", "admin_add", "admin_set", "bank_deposit", "bank_interest"
    );

    @Override
    @Transactional
    public int addCoins(Integer userId, int amount, String sourceType, String sourceId, String description) {
        if (amount <= 0) {
            throw new BusinessException(400, "金币增加金额必须大于0");
        }

        // 双倍金币卡：仅对奖励类来源翻倍
        if (!NON_REWARD_SOURCES.contains(sourceType)) {
            ActiveEffect effect = activeEffectMapper.selectActive(userId, "double_coins");
            if (effect != null && effect.getExpiresAt().isAfter(java.time.LocalDateTime.now())) {
                amount *= 2;
                description = description + "（双倍金币卡加成）";
                log.info("双倍金币卡生效: userId={}, sourceType={}, originalAmount doubled to {}", userId, sourceType, amount);
            } else if (effect != null) {
                activeEffectMapper.expireUserEffects(userId, "double_coins");
            }
        }

        int retries = 3;
        while (retries-- > 0) {
            User user = userMapper.selectById(userId.longValue());
            if (user == null) {
                throw new BusinessException(404, "用户不存在");
            }

            int oldBalance = user.getCoins() != null ? user.getCoins() : 0;
            int newBalance = oldBalance + amount;

            int affected = userMapper.updateCoins(userId, oldBalance, newBalance);
            if (affected > 0) {
                CoinTransaction tx = new CoinTransaction();
                tx.setUserId(userId);
                tx.setChangeAmount(amount);
                tx.setBalanceAfter(newBalance);
                tx.setSourceType(sourceType);
                tx.setSourceId(sourceId);
                tx.setDescription(description);
                coinTransactionMapper.insert(tx);

                log.info("金币增加: userId={}, amount={}, sourceType={}, newBalance={}", userId, amount, sourceType, newBalance);
                return newBalance;
            }

            log.warn("金币增加乐观锁冲突，重试: userId={}, retriesLeft={}", userId, retries);
        }

        throw new BusinessException(500, "金币操作繁忙，请稍后重试");
    }

    @Override
    @Transactional
    public int deductCoins(Integer userId, int amount, String sourceType, String sourceId, String description) {
        if (amount <= 0) {
            throw new BusinessException(400, "金币扣除金额必须大于0");
        }

        int retries = 3;
        while (retries-- > 0) {
            User user = userMapper.selectById(userId.longValue());
            if (user == null) {
                throw new BusinessException(404, "用户不存在");
            }

            int oldBalance = user.getCoins() != null ? user.getCoins() : 0;
            if (oldBalance < amount) {
                throw new BusinessException(400, "金币余额不足");
            }

            int newBalance = oldBalance - amount;

            int affected = userMapper.updateCoins(userId, oldBalance, newBalance);
            if (affected > 0) {
                CoinTransaction tx = new CoinTransaction();
                tx.setUserId(userId);
                tx.setChangeAmount(-amount);
                tx.setBalanceAfter(newBalance);
                tx.setSourceType(sourceType);
                tx.setSourceId(sourceId);
                tx.setDescription(description);
                coinTransactionMapper.insert(tx);

                log.info("金币扣除: userId={}, amount={}, sourceType={}, newBalance={}", userId, amount, sourceType, newBalance);
                return newBalance;
            }

            log.warn("金币扣除乐观锁冲突，重试: userId={}, retriesLeft={}", userId, retries);
        }

        throw new BusinessException(500, "金币操作繁忙，请稍后重试");
    }

    @Override
    @Transactional
    public int setCoins(Integer userId, int amount, String description) {
        if (amount < 0) {
            throw new BusinessException(400, "金币不能为负数");
        }

        User user = userMapper.selectById(userId.longValue());
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }

        int oldBalance = user.getCoins() != null ? user.getCoins() : 0;
        int change = amount - oldBalance;

        userMapper.setCoins(userId, amount);

        CoinTransaction tx = new CoinTransaction();
        tx.setUserId(userId);
        tx.setChangeAmount(change);
        tx.setBalanceAfter(amount);
        tx.setSourceType("admin_set");
        tx.setSourceId(userId.toString());
        tx.setDescription(description);
        coinTransactionMapper.insert(tx);

        log.info("金币设定: userId={}, oldBalance={}, newBalance={}, change={}", userId, oldBalance, amount, change);
        return amount;
    }

    @Override
    public int getBalance(Integer userId) {
        User user = userMapper.selectById(userId.longValue());
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        return user.getCoins() != null ? user.getCoins() : 0;
    }

    @Override
    public boolean hasReward(Integer userId, String sourceType, String sourceId) {
        Long count = coinTransactionMapper.selectCount(
                new LambdaQueryWrapper<CoinTransaction>()
                        .eq(CoinTransaction::getUserId, userId)
                        .eq(CoinTransaction::getSourceType, sourceType)
                        .eq(CoinTransaction::getSourceId, sourceId)
        );
        return count != null && count > 0;
    }

    @Override
    public Map<String, Object> getTransactions(Integer userId, int page, int size) {
        Page<CoinTransaction> pageParam = new Page<>(page, size);
        LambdaQueryWrapper<CoinTransaction> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(CoinTransaction::getUserId, userId)
               .orderByDesc(CoinTransaction::getCreatedAt);
        Page<CoinTransaction> result = coinTransactionMapper.selectPage(pageParam, wrapper);

        Map<String, Object> map = new LinkedHashMap<>();
        map.put("list", result.getRecords());
        map.put("total", result.getTotal());
        map.put("page", result.getCurrent());
        map.put("size", result.getSize());
        return map;
    }
}
