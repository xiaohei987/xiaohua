package com.xiaohua.classapp.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Map;

/**
 * Vmq（V免签）服务端对接客户端。
 *
 * <p>负责「创建订单」「回调验签」「订单状态查询」「关闭订单」四件事。Vmq 监控端装在收款方手机上，
 * 监听微信/支付宝到账通知并上报 Vmq 服务端；Vmq 按上报金额精确匹配待支付订单的 <b>reallyPrice</b>，
 * 匹配后向 notifyUrl 异步回调。
 *
 * <p>对接协议（Vmq 标准，见 Vmq 后台「API 说明」）：
 * <ul>
 *   <li>建单：{@code POST {serverUrl}/createOrder}，表单参数 payId / param / type / price / sign / notifyUrl / returnUrl，
 *       sign = MD5(payId + param + type + price + 通讯密钥)。<b>金额被其它未支付订单占用时云端会自动
 *       偏移几分钱并在响应中返回真正的应付金额 reallyPrice，必须以 reallyPrice 为准通知付款人</b>，
 *       否则付款金额与云端匹配金额不一致会导致永远识别不到账。</li>
 *   <li>异步回调：notifyUrl 收到 payId / param / type / price / reallyPrice / sign，
 *       校验 sign = MD5(payId + param + type + price + reallyPrice + 通讯密钥)。</li>
 *   <li>查单：{@code GET {serverUrl}/getOrder?orderId=...}，state：0 待支付、1 已支付、
 *       2 已支付但回调商户失败（云端不会重发回调，只能靠主动查单补偿）、-1 已过期/已关闭。</li>
 *   <li>关单：{@code POST {serverUrl}/closeOrder}，参数 orderId + sign = MD5(orderId + 通讯密钥)，
 *       本地取消/超时的单要同步关闭云端订单，释放金额占用，避免旧单抢先匹配到账。</li>
 * </ul>
 *
 * <p>注意：不同 Vmq 版本（原版 / vmqfox 等二开）返回字段名(code/errcode/orderId)与端点路径可能略有差异，
 * 部署后请对照 Vmq 后台 API 说明微调。建单失败仅记日志、返回失败，<b>不阻断</b>提现主流程
 * （金币已扣、通知已发，管理员可手动补单）。
 */
@Slf4j
@Service
public class VmqClient {

    /** Vmq 创建订单端点（相对 serverUrl） */
    private static final String CREATE_ORDER_PATH = "/createOrder";
    /** Vmq 订单详情查询端点（按云端 orderId 查） */
    private static final String GET_ORDER_PATH = "/getOrder";
    /** Vmq 关闭未支付订单端点 */
    private static final String CLOSE_ORDER_PATH = "/closeOrder";

    private static final ObjectMapper JSON = new ObjectMapper();

    private final RestTemplate restTemplate;
    private final AppSettingService appSettingService;

    public VmqClient(RestTemplate restTemplate, AppSettingService appSettingService) {
        this.restTemplate = restTemplate;
        this.appSettingService = appSettingService;
    }

    /** 建单结果：云端订单号与实际应付金额 */
    public static class VmqOrder {
        public final boolean success;
        /** Vmq 云端订单号（getOrder/closeOrder 用），部分版本不返回 */
        public final String vmqOrderId;
        /** Vmq 实际应付金额（金额被占用时云端会偏移几分），null 表示云端未返回、沿用请求金额 */
        public final BigDecimal reallyPrice;

        private VmqOrder(boolean success, String vmqOrderId, BigDecimal reallyPrice) {
            this.success = success;
            this.vmqOrderId = vmqOrderId;
            this.reallyPrice = reallyPrice;
        }

        static VmqOrder ok(String vmqOrderId, BigDecimal reallyPrice) {
            return new VmqOrder(true, vmqOrderId, reallyPrice);
        }

        static VmqOrder fail() {
            return new VmqOrder(false, null, null);
        }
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
     * @param payId     订单号（= 提现申请 order_id / 贷款 loan_no）
     * @param type      alipay / wechat
     * @param price     期望应付金额（字符串，保留两位小数，带唯一尾数）
     * @param notifyUrl 到账后 Vmq 异步回调地址（公网可达）
     * @return 成功时携带云端订单号与实际应付金额 reallyPrice（可能被云端偏移几分）
     */
    public VmqOrder createOrder(String payId, String type, String price, String notifyUrl) {
        if (!isConfigured()) {
            log.warn("Vmq 未配置(vmq_server_url/vmq_auth_key)，跳过建单。order={}", payId);
            return VmqOrder.fail();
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

            Map<String, Object> resp = asMap(respObj);
            if (resp != null) {
                // 原版 vmqphp 成功时直接返回订单 JSON（含 orderId/state/reallyPrice），
                // 部分二开用 code==1 / errcode==0 表示成功
                Object orderId = resp.get("orderId");
                boolean ok = (orderId != null && !String.valueOf(orderId).isBlank())
                        || equalsAny(resp.get("code"), 1, "1")
                        || equalsAny(resp.get("errcode"), 0, "0");
                if (ok) {
                    BigDecimal reallyPrice = parseDecimal(resp.get("reallyPrice"));
                    log.info("Vmq 建单成功: order={}, vmqOrderId={}, reallyPrice={}", payId, orderId, reallyPrice);
                    return VmqOrder.ok(orderId == null ? null : String.valueOf(orderId), reallyPrice);
                }
                log.warn("Vmq 建单返回非成功: order={}, resp={}", payId, resp);
                return VmqOrder.fail();
            }
            // 部分版本直接返回 "success" 文本
            String text = String.valueOf(respObj);
            if (text != null && text.toLowerCase().contains("success")) {
                log.info("Vmq 建单成功(text): order={}, price={}", payId, price);
                return VmqOrder.ok(null, null);
            }
            log.warn("Vmq 建单返回非预期: order={}, resp={}", payId, respObj);
            return VmqOrder.fail();
        } catch (Exception e) {
            log.warn("Vmq 建单异常: order={}, error={}", payId, e.getMessage());
            return VmqOrder.fail();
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

    /**
     * 查询云端订单支付状态。
     *
     * @return true 已支付（含「已支付但回调商户失败」的 state=2，云端不会重发回调，需主动补偿）；
     *         false 未支付或已过期/关闭；null 查询失败或无法识别
     */
    public Boolean queryOrderPaid(String vmqOrderId) {
        if (!isConfigured() || isBlank(vmqOrderId)) {
            return null;
        }
        try {
            String url = serverUrl().replaceAll("/+$", "") + GET_ORDER_PATH
                    + "?orderId=" + URLEncoder.encode(vmqOrderId, StandardCharsets.UTF_8);
            Object respObj = restTemplate.getForObject(url, Object.class);
            Map<String, Object> resp = asMap(respObj);
            if (resp == null) {
                log.warn("Vmq 查单返回非预期: vmqOrderId={}, resp={}", vmqOrderId, respObj);
                return null;
            }
            Object state = resp.get("state");
            Integer s = toInt(state);
            if (s == null) {
                log.warn("Vmq 查单无 state 字段: vmqOrderId={}, resp={}", vmqOrderId, resp);
                return null;
            }
            return s == 1 || s == 2;
        } catch (Exception e) {
            log.warn("Vmq 查单异常: vmqOrderId={}, error={}", vmqOrderId, e.getMessage());
            return null;
        }
    }

    /**
     * 关闭云端未支付订单，释放其占用的金额（本地取消/超时后必须调用，
     * 否则旧单仍在云端参与金额匹配，会抢先吃掉新单的到账）。
     * 已支付/已关闭的订单云端会拒绝关闭，视为无害。
     */
    public boolean closeOrder(String vmqOrderId) {
        if (!isConfigured() || isBlank(vmqOrderId)) {
            return false;
        }
        try {
            MultiValueMap<String, String> form = new LinkedMultiValueMap<>();
            form.add("orderId", vmqOrderId);
            form.add("sign", md5(vmqOrderId + authKey()));

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);
            HttpEntity<MultiValueMap<String, String>> entity = new HttpEntity<>(form, headers);

            String url = serverUrl().replaceAll("/+$", "") + CLOSE_ORDER_PATH;
            Object respObj = restTemplate.postForObject(url, entity, Object.class);
            Map<String, Object> resp = asMap(respObj);
            if (resp != null) {
                Integer state = toInt(resp.get("state"));
                if (state != null && state == -1) {
                    return true;
                }
                return equalsAny(resp.get("code"), 1, "1");
            }
            String text = String.valueOf(respObj);
            return text != null && (text.contains("成功") || text.toLowerCase().contains("success"));
        } catch (Exception e) {
            log.warn("Vmq 关单异常: vmqOrderId={}, error={}", vmqOrderId, e.getMessage());
            return false;
        }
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

    /** 宽容解析响应：Map 直接用；String 尝试按 JSON 解析（PHP 端常以 text/html 返回 JSON） */
    @SuppressWarnings("unchecked")
    private Map<String, Object> asMap(Object resp) {
        if (resp instanceof Map) {
            return (Map<String, Object>) resp;
        }
        if (resp instanceof String) {
            String text = ((String) resp).trim();
            if (text.startsWith("{")) {
                try {
                    return JSON.readValue(text, new TypeReference<Map<String, Object>>() {});
                } catch (Exception ignored) {
                    // 非法 JSON，交由调用方按文本处理
                }
            }
        }
        return null;
    }

    private BigDecimal parseDecimal(Object value) {
        if (value == null) return null;
        try {
            return new BigDecimal(String.valueOf(value).trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private Integer toInt(Object value) {
        if (value == null) return null;
        if (value instanceof Number) return ((Number) value).intValue();
        try {
            return Integer.parseInt(String.valueOf(value).trim());
        } catch (NumberFormatException e) {
            return null;
        }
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
