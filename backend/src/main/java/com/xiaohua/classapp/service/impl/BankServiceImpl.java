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
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.DefaultTransactionDefinition;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.TemporalAdjusters;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class BankServiceImpl implements BankService {

    private final UserBankAccountMapper accountMapper;
    private final BankTransactionMapper transactionMapper;
    private final CoinService coinService;
    private final AppSettingService appSettingService;
    private final PlatformTransactionManager transactionManager;

    /** 活期周利率默认 0.1% */
    private static final BigDecimal DEFAULT_CURRENT_WEEKLY_RATE = new BigDecimal("0.001");
    /** 定期周利率默认 1% */
    private static final BigDecimal DEFAULT_FIXED_WEEKLY_RATE = new BigDecimal("0.01");
    /** 定期转出手续费率 20% */
    private static final BigDecimal FIXED_WITHDRAW_FEE_RATE = new BigDecimal("0.20");

    private BigDecimal getCurrentWeeklyRate() {
        return appSettingService.getDecimal("bank_current_weekly_rate", DEFAULT_CURRENT_WEEKLY_RATE);
    }

    private BigDecimal getFixedWeeklyRate() {
        return appSettingService.getDecimal("bank_fixed_weekly_rate", DEFAULT_FIXED_WEEKLY_RATE);
    }

    /**
     * 计算下一个结息日：本周日 00:00:00（若今天就是周日则定为下周日）
     */
    private LocalDateTime getNextInterestPayoutTime() {
        LocalDate today = LocalDate.now();
        LocalDate nextSunday = today.with(TemporalAdjusters.next(DayOfWeek.SUNDAY));
        return nextSunday.atStartOfDay();
    }

    @Override
    public UserBankAccount getOrCreateAccount(Integer userId) {
        LambdaQueryWrapper<UserBankAccount> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(UserBankAccount::getUserId, userId);
        UserBankAccount account = accountMapper.selectOne(wrapper);
        if (account == null) {
            LocalDateTime nextPayout = getNextInterestPayoutTime();
            account = new UserBankAccount();
            account.setUserId(userId);
            account.setCurrentBalance(BigDecimal.ZERO);
            account.setFixedBalance(BigDecimal.ZERO);
            account.setCurrentUpdatedAt(LocalDateTime.now());
            account.setFixedUpdatedAt(LocalDateTime.now());
            account.setNextCurrentInterestAt(nextPayout);
            account.setNextFixedInterestAt(nextPayout);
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

        // 获取账户
        UserBankAccount account = getOrCreateAccount(userId);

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

        // 获取账户
        UserBankAccount account = getOrCreateAccount(userId);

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

        // 计算预计下次结息金额（快照模型：按当前余额 * 周利率）
        BigDecimal currentRate = getCurrentWeeklyRate();
        BigDecimal fixedRate = getFixedWeeklyRate();
        BigDecimal expectedCurrentInterest = account.getCurrentBalance()
                .multiply(currentRate)
                .setScale(2, RoundingMode.HALF_UP);
        BigDecimal expectedFixedInterest = account.getFixedBalance()
                .multiply(fixedRate)
                .setScale(2, RoundingMode.HALF_UP);

        detail.put("currentInterest", expectedCurrentInterest);
        detail.put("fixedInterest", expectedFixedInterest);
        detail.put("nextCurrentInterestAt", account.getNextCurrentInterestAt());
        detail.put("nextFixedInterestAt", account.getNextFixedInterestAt());
        detail.put("totalAssets", account.getCurrentBalance().add(account.getFixedBalance())
                .setScale(2, RoundingMode.HALF_UP));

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
     * 每周日 00:00 执行结息：将利息发放到用户金币账户，不滚入银行存款。
     */
    @Override
    @Scheduled(cron = "0 0 0 * * SUN")
    public void payWeeklyInterest() {
        log.info("开始执行每周银行利息发放...");
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime nextPayout = getNextInterestPayoutTime();

        List<UserBankAccount> accounts = accountMapper.selectList(
                new LambdaQueryWrapper<UserBankAccount>()
                        .le(UserBankAccount::getNextCurrentInterestAt, now)
                        .or()
                        .le(UserBankAccount::getNextFixedInterestAt, now)
        );

        if (accounts == null || accounts.isEmpty()) {
            log.info("没有需要结息的银行账户");
            return;
        }

        BigDecimal currentRate = getCurrentWeeklyRate();
        BigDecimal fixedRate = getFixedWeeklyRate();
        int payoutCount = 0;

        for (UserBankAccount account : accounts) {
            TransactionStatus status = transactionManager.getTransaction(new DefaultTransactionDefinition());
            try {
                boolean paid = payAccountInterest(account, currentRate, fixedRate, nextPayout);
                transactionManager.commit(status);
                if (paid) {
                    payoutCount++;
                }
            } catch (Exception e) {
                transactionManager.rollback(status);
                log.warn("银行账户结息失败并已回滚: userId={}, error={}", account.getUserId(), e.getMessage());
            }
        }

        log.info("每周银行利息发放完成：共处理 {} 个账户", payoutCount);
    }

    /**
     * 为单个账户发放利息，返回是否实际发放了利息。
     */
    private boolean payAccountInterest(UserBankAccount account, BigDecimal currentRate,
                                       BigDecimal fixedRate, LocalDateTime nextPayout) {
        boolean paid = false;
        Integer userId = account.getUserId();

        // 活期结息
        if (account.getNextCurrentInterestAt() != null
                && !account.getNextCurrentInterestAt().isAfter(LocalDateTime.now())) {
            BigDecimal interest = account.getCurrentBalance()
                    .multiply(currentRate)
                    .setScale(2, RoundingMode.HALF_UP);
            if (interest.compareTo(BigDecimal.ZERO) > 0) {
                int coins = interest.setScale(0, RoundingMode.HALF_UP).intValue();
                if (coins > 0) {
                    coinService.addCoins(userId, coins, "bank_interest", null,
                            "活期存款周利息 " + coins + " 金币");
                }

                BankTransaction tx = new BankTransaction();
                tx.setUserId(userId);
                tx.setTxType("interest_current");
                tx.setAccountType("current");
                tx.setAmount(BigDecimal.ZERO);
                tx.setFee(BigDecimal.ZERO);
                tx.setInterestEarned(interest);
                tx.setBalanceAfter(account.getCurrentBalance());
                tx.setDescription("活期存款周利息 " + interest.setScale(2, RoundingMode.HALF_UP) + " 金币，已发放到金币账户");
                transactionMapper.insert(tx);
                paid = true;
            }
            accountMapper.updateNextCurrentInterestAt(userId, nextPayout);
        }

        // 定期结息
        if (account.getNextFixedInterestAt() != null
                && !account.getNextFixedInterestAt().isAfter(LocalDateTime.now())) {
            BigDecimal interest = account.getFixedBalance()
                    .multiply(fixedRate)
                    .setScale(2, RoundingMode.HALF_UP);
            if (interest.compareTo(BigDecimal.ZERO) > 0) {
                int coins = interest.setScale(0, RoundingMode.HALF_UP).intValue();
                if (coins > 0) {
                    coinService.addCoins(userId, coins, "bank_interest", null,
                            "定期存款周利息 " + coins + " 金币");
                }

                BankTransaction tx = new BankTransaction();
                tx.setUserId(userId);
                tx.setTxType("interest_fixed");
                tx.setAccountType("fixed");
                tx.setAmount(BigDecimal.ZERO);
                tx.setFee(BigDecimal.ZERO);
                tx.setInterestEarned(interest);
                tx.setBalanceAfter(account.getFixedBalance());
                tx.setDescription("定期存款周利息 " + interest.setScale(2, RoundingMode.HALF_UP) + " 金币，已发放到金币账户");
                transactionMapper.insert(tx);
                paid = true;
            }
            accountMapper.updateNextFixedInterestAt(userId, nextPayout);
        }

        return paid;
    }
}
