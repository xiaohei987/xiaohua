package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.UserService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.TestingAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 管理端保存复习阶梯配置的校验路径：非法轮数/间隔返回 400 且不落库，合法阶梯放行。
 * 走纯单测：伪造 SecurityContext 的 admin 身份，mock 三个协作服务。
 */
class AdminCoinControllerTest {

    private CoinSettingService coinSettingService;
    private AdminCoinController controller;

    @BeforeEach
    void setUpAdminContext() {
        User admin = new User();
        admin.setId(1L);
        admin.setRole("admin");
        UserService userService = mock(UserService.class);
        when(userService.getById(1L)).thenReturn(admin);
        SecurityContextHolder.getContext()
                .setAuthentication(new TestingAuthenticationToken("1", "n/a"));

        coinSettingService = mock(CoinSettingService.class);
        // 配置缺失时返回各调用方给的默认值（与生产语义一致）
        when(coinSettingService.getValue(anyString(), anyInt()))
                .thenAnswer(invocation -> invocation.getArgument(1));
        controller = new AdminCoinController(coinSettingService, userService, mock(CoinService.class));
    }

    @AfterEach
    void clearContext() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void saveRejectsOutOfRangeRounds() {
        BusinessException e = assertThrows(BusinessException.class,
                () -> controller.updateSettings(Map.of("knowledge_recite_rounds", 0)));

        assertEquals(400, e.getCode());
        assertTrue(e.getMessage().contains("复习轮数"));
        verify(coinSettingService, never()).updateSettings(anyMap());
    }

    @Test
    void saveRejectsNonPositiveInterval() {
        BusinessException e = assertThrows(BusinessException.class, () -> controller.updateSettings(Map.of(
                "knowledge_recite_rounds", 3,
                "knowledge_recite_interval_1", 2,
                "knowledge_recite_interval_2", 0,
                "knowledge_recite_interval_3", 10)));

        assertTrue(e.getMessage().contains("第 2 轮"));
        verify(coinSettingService, never()).updateSettings(anyMap());
    }

    @Test
    void saveAcceptsValidLadder() {
        Map<String, Integer> ladder = Map.of(
                "knowledge_recite_rounds", 3,
                "knowledge_recite_interval_1", 2,
                "knowledge_recite_interval_2", 5,
                "knowledge_recite_interval_3", 10);

        controller.updateSettings(ladder);

        verify(coinSettingService).updateSettings(ladder);
    }

    @Test
    void saveSkipsLadderValidationForUnrelatedKeys() {
        controller.updateSettings(Map.of("task_daily_reward", 5));

        verify(coinSettingService).updateSettings(Map.of("task_daily_reward", 5));
    }
}
