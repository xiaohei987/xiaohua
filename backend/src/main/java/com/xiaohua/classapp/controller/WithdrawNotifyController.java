package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.service.VmqClient;
import com.xiaohua.classapp.service.WithdrawService;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * Vmq（V免签）到账回调端点。
 *
 * <p>匿名访问（WebSecurityConfig 放行），靠 VmqClient.verifyNotify 校验签名防伪造。
 * Vmq 监控端检测到收款后，Vmq 服务端按金额匹配到订单，向此处异步回调
 * payId/param/type/price/reallyPrice/sign，成功返回 "success"。
 *
 * <p>同时兼容 GET（query）与 POST（表单）两种回调方式。
 */
@RestController
@RequestMapping("/api/withdraw/notify")
@RequiredArgsConstructor
public class WithdrawNotifyController {

    private static final Logger log = LoggerFactory.getLogger(WithdrawNotifyController.class);

    private final WithdrawService withdrawService;
    private final VmqClient vmqClient;

    @GetMapping
    public String notifyGet(
            @RequestParam(value = "payId", required = false) String payId,
            @RequestParam(value = "param", required = false) String param,
            @RequestParam(value = "type", required = false) String type,
            @RequestParam(value = "price", required = false) String price,
            @RequestParam(value = "reallyPrice", required = false) String reallyPrice,
            @RequestParam(value = "sign", required = false) String sign) {
        return handle(payId, param, type, price, reallyPrice, sign);
    }

    @PostMapping
    public String notifyPost(@RequestParam Map<String, String> params) {
        return handle(
                params.get("payId"),
                params.get("param"),
                params.get("type"),
                params.get("price"),
                params.get("reallyPrice"),
                params.get("sign"));
    }

    private String handle(String payId, String param, String type, String price,
                          String reallyPrice, String sign) {
        if (!vmqClient.verifyNotify(payId, param, type, price, reallyPrice, sign)) {
            log.warn("Vmq 回调验签失败: payId={}, price={}", payId, price);
            return "fail";
        }
        boolean ok = withdrawService.markPaid(payId, reallyPrice != null && !reallyPrice.isBlank() ? reallyPrice : price);
        log.info("Vmq 回调处理: payId={}, result={}", payId, ok ? "success" : "ignored");
        return ok ? "success" : "fail";
    }
}
