package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.BankTransaction;
import com.xiaohua.classapp.entity.UserBankAccount;
import com.xiaohua.classapp.mapper.BankTransactionMapper;
import com.xiaohua.classapp.mapper.UserBankAccountMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.BankService;
import com.xiaohua.classapp.service.CoinService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class BankServiceImpl implements BankService {

    private final UserBankAccountMapper accountMapper;
    private final BankTransactionMapper transactionMapper;
    private final CoinService coinService;
    private final AppSettingService appSettingService;

    /** 活期周利率默认 0.1% */
    private static final BigDecimal DEFAULT_CURRENT_WEEKLY_RATE = new BigDecimal("0.001");
    /** 定期周利率默认 1% */
    private static final BigDecimal DEFAULT_FIXED_WEEKLY_RATE = new BigDecimal("0.01");
    /** 定期转出手续费率 20% */
    private static final BigDecimal FIXED_WITHDRAW_FEE_RATE = new BigDecimal("0.20");
    /** 每周天数 */
    private static final BigDecimal DAYS_PER_WEEK = new BigDecimal("7");

    private BigDecimal getCurrentWeeklyRate() {
        return appSettingService.getDecimal("bank_current_weekly_rate", DEFAULT_CURRENT_WEEKLY_RATE);
    }

    private BigDecimal getFixedWeeklyRate() {
        return appSettingService.getDecimal("bank_fixed_weekly_rate", DEFAULT_FIXED_WEEKLY_RATE);
    }

    @Override
    public UserBankAccount getOrCreateAccount(Integer userId) {
        LambdaQueryWrapper<UserBankAccount> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(UserBankAccount::getUserId, userId);
        UserBankAccount account = accountMapper.selectOne(wrapper);
        if (account == null) {
            account = new UserBankAccount();
            account.setUserId(userId);
            account.setCurrentBalance(BigDecimal.ZERO);
            account.setFixedBalance(BigDecimal.ZERO);
            account.setCurrentUpdatedAt(LocalDateTime.now());
            account.setFixedUpdatedAt(LocalDateTime.now());
            accountMapper.insert(account);
        }
        return account;
    }

    @Override
    @Transactional
    public UserBankAccount deposit(Integer userId, String accountType, int amount) {
        if (amount <= 0) {
            throw new BusinessException(400, "存入金额必须大于0");
        }
        if (!"current".equals(accountType) && !"fixed".equals(accountType)) {
            throw new BusinessException(400, "账户类型错误");
        }

        // 扣除用户金币
        coinService.deductCoins(userId, amount, "bank_deposit", null,
                "存入" + ("current".equals(accountType) ? "活期" : "定期") + "存款 " + amount + " 金币");

        // 获取账户并结算利息
        UserBankAccount account = getOrCreateAccount(userId);
        settleInterest(account);

        // 更新存款余额
        if ("current".equals(accountType)) {
            BigDecimal newBalance = account.getCurrentBalance().add(BigDecimal.valueOf(amount));
            accountMapper.updateCurrentBalance(userId, newBalance);
            account.setCurrentBalance(newBalance);
        } else {
            BigDecimal newBalance = account.getFixedBalance().add(BigDecimal.valueOf(amount));
            accountMapper.updateFixedBalance(userId, newBalance);
            account.setFixedBalance(newBalance);
        }

        // 记录交易
        BankTransaction tx = new BankTransaction();
        tx.setUserId(userId);
        tx.setTxType("deposit");
        tx.setAccountType(accountType);
        tx.setAmount(BigDecimal.valueOf(amount));
        tx.setFee(BigDecimal.ZERO);
        tx.setInterestEarned(BigDecimal.ZERO);
        tx.setBalanceAfter("current".equals(accountType) ? account.getCurrentBalance() : account.getFixedBalance());
        tx.setDescription("存入" + ("current".equals(accountType) ? "活期" : "定期") + " " + amount + " 金币");
        transactionMapper.insert(tx);

        log.info("银行存款: userId={}, accountType={}, amount={}", userId, accountType, amount);
        return account;
    }

    @Override
    @Transactional
    public UserBankAccount withdraw(Integer userId, String accountType, int amount) {
        if (amount <= 0) {
            throw new BusinessException(400, "转出金额必须大于0");
        }
        if (!"current".equals(accountType) && !"fixed".equals(accountType)) {
            throw new BusinessException(400, "账户类型错误");
        }

        // 获取账户并结算利息
        UserBankAccount account = getOrCreateAccount(userId);
        settleInterest(account);

        boolean isCurrent = "current".equals(accountType);
        BigDecimal balance = isCurrent ? account.getCurrentBalance() : account.getFixedBalance();

        if (balance.compareTo(BigDecimal.valueOf(amount)) < 0) {
            throw new BusinessException(400, "存款余额不足");
        }

        // 计算手续费
        BigDecimal fee = BigDecimal.ZERO;
        if (!isCurrent) {
            fee = BigDecimal.valueOf(amount).multiply(FIXED_WITHDRAW_FEE_RATE)
                    .setScale(4, RoundingMode.HALF_UP);
        }
        BigDecimal actualAmount = BigDecimal.valueOf(amount).subtract(fee);

        // 更新存款余额
        BigDecimal newBalance = balance.subtract(BigDecimal.valueOf(amount));
        if (isCurrent) {
            accountMapper.updateCurrentBalance(userId, newBalance);
            account.setCurrentBalance(newBalance);
        } else {
            accountMapper.updateFixedBalance(userId, newBalance);
            account.setFixedBalance(newBalance);
        }

        // 增加用户金币（扣除手续费后的实际金额）
        int actualCoins = actualAmount.setScale(0, RoundingMode.HALF_UP).intValue();
        if (actualCoins > 0) {
            coinService.addCoins(userId, actualCoins, "bank_withdraw", null,
                    "从" + (isCurrent ? "活期" : "定期") + "转出 " + amount + " 金币" +
                            (fee.compareTo(BigDecimal.ZERO) > 0 ? "，手续费 " + fee.setScale(0, RoundingMode.HALF_UP).intValue() + " 金币" : ""));
        }

        // 记录交易
        BankTransaction tx = new BankTransaction();
        tx.setUserId(userId);
        tx.setTxType("withdraw");
        tx.setAccountType(accountType);
        tx.setAmount(BigDecimal.valueOf(amount));
        tx.setFee(fee);
        tx.setInterestEarned(BigDecimal.ZERO);
        tx.setBalanceAfter(newBalance);
        tx.setDescription("从" + (isCurrent ? "活期" : "定期") + "转出 " + amount + " 金币" +
                (fee.compareTo(BigDecimal.ZERO) > 0 ? "，手续费 " + fee.setScale(0, RoundingMode.HALF_UP).intValue() + " 金币，实际到账 " + actualCoins + " 金币" : ""));
        transactionMapper.insert(tx);

        log.info("银行转出: userId={}, accountType={}, amount={}, fee={}", userId, accountType, amount, fee);
        return account;
    }

    @Override
    public Map<String, Object> getAccountDetail(Integer userId) {
        UserBankAccount account = getOrCreateAccount(userId);

        Map<String, Object> detail = new LinkedHashMap<>();
        detail.put("currentBalance", account.getCurrentBalance().setScale(2, RoundingMode.HALF_UP));
        detail.put("fixedBalance", account.getFixedBalance().setScale(2, RoundingMode.HALF_UP));
        detail.put("currentUpdatedAt", account.getCurrentUpdatedAt());
        detail.put("fixedUpdatedAt", account.getFixedUpdatedAt());

        // 计算当前利息（仅展示用，不实际结息）
        BigDecimal currentRate = getCurrentWeeklyRate();
        BigDecimal fixedRate = getFixedWeeklyRate();
        BigDecimal currentInterest = calculateInterest(account.getCurrentBalance(),
                account.getCurrentUpdatedAt(), currentRate);
        BigDecimal fixedInterest = calculateInterest(account.getFixedBalance(),
                account.getFixedUpdatedAt(), fixedRate);
        detail.put("currentInterest", currentInterest.setScale(2, RoundingMode.HALF_UP));
        detail.put("fixedInterest", fixedInterest.setScale(2, RoundingMode.HALF_UP));
        detail.put("totalAssets", account.getCurrentBalance().add(account.getFixedBalance())
                .add(currentInterest).add(fixedInterest).setScale(2, RoundingMode.HALF_UP));

        return detail;
    }

    @Override
    public Map<String, Object> getTransactions(Integer userId, int page, int size) {
        Page<BankTransaction> pageParam = new Page<>(page, size);
        LambdaQueryWrapper<BankTransaction> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(BankTransaction::getUserId, userId)
                .orderByDesc(BankTransaction::getCreatedAt);
        Page<BankTransaction> result = transactionMapper.selectPage(pageParam, wrapper);

        Map<String, Object> map = new LinkedHashMap<>();
        map.put("list", result.getRecords());
        map.put("total", result.getTotal());
        map.put("page", result.getCurrent());
        map.put("size", result.getSize());
        return map;
    }

    /**
     * 结算账户利息：将利息加入本金，更新更新时间
     * 使用 CAS 更新防止并发重复结息
     */
    private void settleInterest(UserBankAccount account) {
        BigDecimal currentRate = getCurrentWeeklyRate();
        BigDecimal fixedRate = getFixedWeeklyRate();
        BigDecimal currentInterest = calculateInterest(account.getCurrentBalance(),
                account.getCurrentUpdatedAt(), currentRate);
        BigDecimal fixedInterest = calculateInterest(account.getFixedBalance(),
                account.getFixedUpdatedAt(), fixedRate);

        if (currentInterest.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal oldBalance = account.getCurrentBalance();
            BigDecimal newBalance = oldBalance.add(currentInterest);
            int affected = accountMapper.casUpdateCurrentBalance(account.getUserId(), oldBalance, newBalance);
            if (affected > 0) {
                account.setCurrentBalance(newBalance);
                account.setCurrentUpdatedAt(LocalDateTime.now());

                BankTransaction tx = new BankTransaction();
                tx.setUserId(account.getUserId());
                tx.setTxType("interest_current");
                tx.setAccountType("current");
                tx.setAmount(BigDecimal.ZERO);
                tx.setFee(BigDecimal.ZERO);
                tx.setInterestEarned(currentInterest);
                tx.setBalanceAfter(newBalance);
                tx.setDescription("活期存款结息 " + currentInterest.setScale(2, RoundingMode.HALF_UP) + " 金币");
                transactionMapper.insert(tx);
            }
        }

        if (fixedInterest.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal oldBalance = account.getFixedBalance();
            BigDecimal newBalance = oldBalance.add(fixedInterest);
            int affected = accountMapper.casUpdateFixedBalance(account.getUserId(), oldBalance, newBalance);
            if (affected > 0) {
                account.setFixedBalance(newBalance);
                account.setFixedUpdatedAt(LocalDateTime.now());

                BankTransaction tx = new BankTransaction();
                tx.setUserId(account.getUserId());
                tx.setTxType("interest_fixed");
                tx.setAccountType("fixed");
                tx.setAmount(BigDecimal.ZERO);
                tx.setFee(BigDecimal.ZERO);
                tx.setInterestEarned(fixedInterest);
                tx.setBalanceAfter(newBalance);
                tx.setDescription("定期存款结息 " + fixedInterest.setScale(2, RoundingMode.HALF_UP) + " 金币");
                transactionMapper.insert(tx);
            }
        }
    }

    /**
     * 计算利息：本金 × 周利率 × 已过去周数
     */
    private BigDecimal calculateInterest(BigDecimal principal, LocalDateTime lastUpdate, BigDecimal weeklyRate) {
        if (principal.compareTo(BigDecimal.ZERO) <= 0) {
            return BigDecimal.ZERO;
        }
        long days = Duration.between(lastUpdate, LocalDateTime.now()).toDays();
        if (days <= 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal weeks = BigDecimal.valueOf(days).divide(DAYS_PER_WEEK, 10, RoundingMode.HALF_UP);
        return principal.multiply(weeklyRate).multiply(weeks).setScale(4, RoundingMode.HALF_UP);
    }
}
