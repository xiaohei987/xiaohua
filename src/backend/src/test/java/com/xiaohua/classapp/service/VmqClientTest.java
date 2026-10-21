package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpEntity;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class VmqClientTest {

    @Mock
    private RestTemplate restTemplate;

    @Mock
    private AppSettingService appSettingService;

    @Test
    void createOrderUsesNumericVmqPaymentType() {
        stubSettings();
        when(restTemplate.postForObject(anyString(), any(), eq(Object.class)))
                .thenReturn(Map.of("orderId", 88, "state", 0, "reallyPrice", "10.01"));

        VmqClient client = new VmqClient(restTemplate, appSettingService);
        VmqClient.VmqOrder order = client.createOrder("WD1001", "wechat", "10.01", "https://app.test/notify");

        assertTrue(order.success);
        assertEquals("88", order.vmqOrderId);
        assertEquals(0, order.reallyPrice.compareTo(new BigDecimal("10.01")));

        ArgumentCaptor<HttpEntity> captor = ArgumentCaptor.forClass(HttpEntity.class);
        verify(restTemplate).postForObject(eq("https://vmq.test/createOrder"),
                captor.capture(), eq(Object.class));
        @SuppressWarnings("unchecked")
        MultiValueMap<String, String> form = (MultiValueMap<String, String>) captor.getValue().getBody();
        assertEquals("1", form.getFirst("type"));
        assertEquals(md5("WD1001" + "" + "1" + "10.01" + "secret"), form.getFirst("sign"));
    }

    @Test
    void createOrderFailsOnErrorText() {
        stubSettings();
        when(restTemplate.postForObject(anyString(), any(), eq(Object.class)))
                .thenReturn("监控端未连接");

        VmqClient client = new VmqClient(restTemplate, appSettingService);
        VmqClient.VmqOrder order = client.createOrder("WD1001", "wechat", "10.01", "https://app.test/notify");

        assertFalse(order.success);
        assertNull(order.vmqOrderId);
        assertNull(order.reallyPrice);
    }

    @Test
    void verifyNotifyAcceptsEmptyReallyPriceWhenSignedAsEmpty() {
        stubSettings();
        VmqClient client = new VmqClient(restTemplate, appSettingService);
        String sign = md5("LN1001" + "" + "2" + "10.00" + "" + "secret");

        assertTrue(client.verifyNotify("LN1001", "", "2", "10.00", null, sign));
    }

    @Test
    void queryOrderPaidTreatsCallbackFailedStateAsPaid() {
        stubSettings();
        when(restTemplate.getForObject(eq("https://vmq.test/getOrder?orderId=88"), eq(Object.class)))
                .thenReturn(Map.of("orderId", 88, "state", 2));
        when(restTemplate.getForObject(eq("https://vmq.test/getOrder?orderId=89"), eq(Object.class)))
                .thenReturn(Map.of("orderId", 89, "state", 0));
        when(restTemplate.getForObject(eq("https://vmq.test/getOrder?orderId=90"), eq(Object.class)))
                .thenReturn("云端订单编号不存在");

        VmqClient client = new VmqClient(restTemplate, appSettingService);

        // state=2 已支付但回调商户失败：云端不会重发回调，必须视为已支付以便对账补偿
        assertEquals(Boolean.TRUE, client.queryOrderPaid("88"));
        assertEquals(Boolean.FALSE, client.queryOrderPaid("89"));
        assertNull(client.queryOrderPaid("90"));
    }

    @Test
    void closeOrderSignsOrderIdWithKey() {
        stubSettings();
        when(restTemplate.postForObject(anyString(), any(), eq(Object.class)))
                .thenReturn(Map.of("state", -1));

        VmqClient client = new VmqClient(restTemplate, appSettingService);
        assertTrue(client.closeOrder("88"));

        ArgumentCaptor<HttpEntity> captor = ArgumentCaptor.forClass(HttpEntity.class);
        verify(restTemplate).postForObject(eq("https://vmq.test/closeOrder"),
                captor.capture(), eq(Object.class));
        @SuppressWarnings("unchecked")
        MultiValueMap<String, String> form = (MultiValueMap<String, String>) captor.getValue().getBody();
        assertEquals("88", form.getFirst("orderId"));
        assertEquals(md5("88" + "secret"), form.getFirst("sign"));
    }

    private void stubSettings() {
        when(appSettingService.getString("vmq_server_url", "")).thenReturn("https://vmq.test");
        when(appSettingService.getString("vmq_auth_key", "")).thenReturn("secret");
    }

    private static String md5(String value) {
        try {
            byte[] bytes = MessageDigest.getInstance("MD5")
                    .digest(value.getBytes(StandardCharsets.UTF_8));
            StringBuilder result = new StringBuilder(bytes.length * 2);
            for (byte valueByte : bytes) {
                result.append(String.format("%02x", valueByte));
            }
            return result.toString();
        } catch (Exception e) {
            throw new AssertionError(e);
        }
    }
}
