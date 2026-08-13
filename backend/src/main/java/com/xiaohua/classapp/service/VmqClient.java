package com.xiaohua.classapp.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Map;

/**
 * Vmq（V免签）服务端对接客户端。
 *
 * <p>仅负责「创建订单」与「回调验签」两件事。Vmq 监控端装在收款方（提现学生）手机上，
 * 监听微信/支付宝到账通知并上报 Vmq 服务端；Vmq 用上报金额精确匹配待支付订单，匹配后
 * 向 notifyUrl 异步回调。
 *
 * <p>对接协议（Vmq 标准，见 Vmq 后台「API 说明」）：
 * <ul>
 *   <li>建单：{@code POST {serverUrl}/createOrder}，表单参数 payId / param / type / price / sign / notifyUrl / returnUrl，
 *       sign = MD5(payId + param + type + price + 通讯密钥)。</li>
 *   <li>异步回调：notifyUrl 收到 payId / param / type / price / reallyPrice / sign，
 *       校验 sign = MD5(payId + param + type + price + reallyPrice + 通讯密钥)。</li>
 * </ul>
 *
 * <p>注意：不同 Vmq 版本（原版 / vmqfox 等二开）返回字段名(code/errcode/code==1)与端点路径可能略有差异，
 * 部署后请对照 Vmq 后台 API 说明微调 {@link #CREATE_ORDER_PATH} 与成功判定逻辑。
 * 建单失败仅记日志、返回 false，<b>不阻断</b>提现主流程（金币已扣、通知已发，管理员可手动补单）。
 */
@Slf4j
@Service
public class VmqClient {

    /** Vmq 创建订单端点（相对 serverUrl） */
    private static final String CREATE_ORDER_PATH = "/createOrder";

    private final RestTemplate restTemplate;
    private final AppSettingService appSettingService;

    public VmqClient(RestTemplate restTemplate, AppSettingService appSettingService) {
        this.restTemplate = restTemplate;
        this.appSettingService = appSettingService;
    }

    /** Vmq 是否已配置 server_url 与 auth_key */
    public boolean isConfigured() {
        String url = serverUrl();
        String key = authKey();
        return url != null && !url.isBlank() && key != null && !key.isBlank();
    }

    private String serverUrl() {
        return appSettingService.getString("vmq_server_url", "");
    }

    private String authKey() {
        return appSettingService.getString("vmq_auth_key", "");
    }

    /**
     * 创建 Vmq 订单。
     *
     * @param payId     订单号（= 提现申请 order_id）
     * @param type      alipay / wechat
     * @param price     应付金额（字符串，保留两位小数，带唯一尾数）
     * @param notifyUrl 到账后 Vmq 异步回调地址（公网可达）
     * @return true 表示 Vmq 接单成功
     */
    @SuppressWarnings("unchecked")
    public boolean createOrder(String payId, String type, String price, String notifyUrl) {
        if (!isConfigured()) {
            log.warn("Vmq 未配置(vmq_server_url/vmq_auth_key)，跳过建单。order={}", payId);
            return false;
        }
        try {
            String vmqType = toVmqType(type);
            String param = "";
            String sign = md5(payId + param + vmqType + price + authKey());

            MultiValueMap<String, String> form = new LinkedMultiValueMap<>();
            form.add("payId", payId);
            form.add("param", param);
            form.add("type", vmqType);
            form.add("price", price);
            form.add("sign", sign);
            form.add("notifyUrl", notifyUrl);
            // 提现无浏览器同步跳转，returnUrl 仅占位，避免部分 Vmq 版本校验非空
            form.add("returnUrl", notifyUrl);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);
            HttpEntity<MultiValueMap<String, String>> entity = new HttpEntity<>(form, headers);

            String url = serverUrl().replaceAll("/+$", "") + CREATE_ORDER_PATH;
            Object respObj = restTemplate.postForObject(url, entity, Object.class);

            // 不同 Vmq 版本返回结构不一（Map 或 String），尽量宽容判定
            if (respObj instanceof Map) {
                Map<String, Object> resp = (Map<String, Object>) respObj;
                Object code = resp.get("code");
                boolean ok = equalsAny(code, 1, "1")
                        || equalsAny(resp.get("errcode"), 0, "0");
                if (ok) {
                    log.info("Vmq 建单成功: order={}, price={}, type={}", payId, price, type);
                    return true;
                }
                log.warn("Vmq 建单返回非成功: order={}, resp={}", payId, resp);
            } else {
                // 部分版本直接返回 "success" 文本
                String text = String.valueOf(respObj);
                if (text != null && text.toLowerCase().contains("success")) {
                    log.info("Vmq 建单成功(text): order={}, price={}", payId, price);
                    return true;
                }
                log.warn("Vmq 建单返回非预期: order={}, resp={}", payId, respObj);
            }
            return false;
        } catch (Exception e) {
            log.warn("Vmq 建单异常: order={}, error={}", payId, e.getMessage());
            return false;
        }
    }

    /**
     * 校验 Vmq 异步回调签名，防伪造。仅当 Vmq 已配置且签名匹配时返回 true。
     */
    public boolean verifyNotify(String payId, String param, String type, String price,
                                String reallyPrice, String sign) {
        if (!isConfigured() || isBlank(payId) || isBlank(type) || isBlank(price)
                || sign == null || sign.isBlank()) {
            return false;
        }
        String p = param == null ? "" : param;
        String actualReallyPrice = reallyPrice == null ? "" : reallyPrice;
        String expected = md5(payId + p + type + price + actualReallyPrice + authKey());
        return expected.equalsIgnoreCase(sign);
    }

    /** VMQ standard payment types: WeChat=1, Alipay=2. */
    private String toVmqType(String type) {
        if ("wechat".equalsIgnoreCase(type) || "1".equals(type)) return "1";
        if ("alipay".equalsIgnoreCase(type) || "2".equals(type)) return "2";
        throw new IllegalArgumentException("Unsupported VMQ payment type: " + type);
    }

    private boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    private boolean equalsAny(Object actual, Object... expected) {
        if (actual == null) return false;
        for (Object e : expected) {
            if (actual instanceof Number && e instanceof Number) {
                if (((Number) actual).intValue() == ((Number) e).intValue()) return true;
            } else if (String.valueOf(actual).equals(String.valueOf(e))) {
                return true;
            }
        }
        return false;
    }

    private String md5(String s) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] bytes = md.digest(s.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(bytes.length * 2);
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("MD5 计算失败", e);
        }
    }
}
