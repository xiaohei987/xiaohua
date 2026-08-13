package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpEntity;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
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
        when(restTemplate.postForObject(org.mockito.ArgumentMatchers.anyString(),
                org.mockito.ArgumentMatchers.any(), org.mockito.ArgumentMatchers.eq(Object.class)))
                .thenReturn(Map.of("code", 1));

        VmqClient client = new VmqClient(restTemplate, appSettingService);
        assertTrue(client.createOrder("WD1001", "wechat", "10.01", "https://app.test/notify"));

        ArgumentCaptor<HttpEntity> captor = ArgumentCaptor.forClass(HttpEntity.class);
        verify(restTemplate).postForObject(org.mockito.ArgumentMatchers.eq("https://vmq.test/createOrder"),
                captor.capture(), org.mockito.ArgumentMatchers.eq(Object.class));
        @SuppressWarnings("unchecked")
        MultiValueMap<String, String> form = (MultiValueMap<String, String>) captor.getValue().getBody();
        assertEquals("1", form.getFirst("type"));
        assertEquals(md5("WD1001" + "" + "1" + "10.01" + "secret"), form.getFirst("sign"));
    }

    @Test
    void verifyNotifyAcceptsEmptyReallyPriceWhenSignedAsEmpty() {
        stubSettings();
        VmqClient client = new VmqClient(restTemplate, appSettingService);
        String sign = md5("LN1001" + "" + "2" + "10.00" + "" + "secret");

        assertTrue(client.verifyNotify("LN1001", "", "2", "10.00", null, sign));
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
