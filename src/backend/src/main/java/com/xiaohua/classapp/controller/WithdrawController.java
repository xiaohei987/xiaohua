package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.WithdrawService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 用户端提现接口（JWT 鉴权）
 */
@RestController
@RequestMapping("/api/withdraw")
@RequiredArgsConstructor
public class WithdrawController {

    private final WithdrawService withdrawService;

    /** 我的信息：收款码、进行中申请、兑换比例、金币余额 */
    @GetMapping("/info")
    public ApiResponse<Map<String, Object>> info() {
        return ApiResponse.ok(withdrawService.getMyInfo(getCurrentUserId()));
    }

    /** 上传/更新个人收款码 */
    @PostMapping("/qrcode")
    public ApiResponse<Void> uploadQrcode(@RequestBody Map<String, Object> body) {
        String channel = (String) body.get("channel");
        String imageUrl = (String) body.get("imageUrl");
        withdrawService.uploadQrcode(getCurrentUserId(), channel, imageUrl);
        return ApiResponse.ok("上传成功", null);
    }

    /** 发起提现 */
    @PostMapping("/apply")
    public ApiResponse<Map<String, Object>> apply(@RequestBody Map<String, Object> body) {
        // 非数字/缺失时落到 0，由 service 的金额校验返回 400，而不是 NPE 500
        int coinAmount = body.get("coinAmount") instanceof Number n ? n.intValue() : 0;
        String channel = (String) body.get("channel");
        Map<String, Object> detail = withdrawService.apply(getCurrentUserId(), coinAmount, channel);
        return ApiResponse.ok(Map.of(
                "request", detail,
                "message", "提现申请已提交，请通知人于规定时间内付款"
        ));
    }

    /** 我的提现记录 */
    @GetMapping("/requests")
    public ApiResponse<Map<String, Object>> requests(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.ok(withdrawService.getMyRequests(getCurrentUserId(), page, size));
    }

    /** 取消进行中的提现 */
    @PostMapping("/cancel/{id}")
    public ApiResponse<Void> cancel(@PathVariable Integer id) {
        withdrawService.cancel(getCurrentUserId(), id);
        return ApiResponse.ok("已取消，金币已退回", null);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
