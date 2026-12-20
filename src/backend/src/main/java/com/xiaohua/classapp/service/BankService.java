package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.UserBankAccount;

import java.math.BigDecimal;
import java.util.Map;

public interface BankService {

    /** 获取或创建用户银行账户 */
    UserBankAccount getOrCreateAccount(Integer userId);

    /** 存入金币到银行 */
    UserBankAccount deposit(Integer userId, String accountType, int amount);

    /** 从银行转出金币 */
    UserBankAccount withdraw(Integer userId, String accountType, int amount);

    /** 获取银行账户详情（含实时利息） */
    Map<String, Object> getAccountDetail(Integer userId);

    /** 获取交易记录 */
    Map<String, Object> getTransactions(Integer userId, int page, int size);

    /** 每周结息：将利息发放到用户金币账户 */
    void payWeeklyInterest();
}
