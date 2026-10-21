"""提现链路：信息与申请记录只读 + 申请校验错误分支 + Vmq 回调验签。

外部服务红线：/apply 通过全部校验后会真实扣币并外呼 Vmq 建单 + 企业微信通知。
联调只打两类安全分支：
- coinAmount=0 → 400（校验链前端，不扣币）；
- 超大金额 → 400「余额不足」（余额校验在写库之前，同样不扣币不外呼）。
/api/withdraw/notify 是匿名回调端点，响应是纯文本 "success"/"fail"，不走 ApiResponse。
"""

from xharness.base import BackendTest


class WithdrawGuardTest(BackendTest):

    def test_info_and_requests_readonly(self):
        data = self.ok(self.client.get("/api/withdraw/info", token=self.token))
        self.assertIsInstance(data, dict)
        data = self.ok(self.client.get("/api/withdraw/requests?page=1&size=5", token=self.token))
        self.assertIsInstance(data, dict)

    def test_apply_rejects_zero_amount(self):
        resp = self.client.post("/api/withdraw/apply", json_body={
            "coinAmount": 0, "channel": "wechat",
        }, token=self.token)
        self.assert_code(resp, 400, 400)

    def test_apply_rejects_amount_over_balance(self):
        """先上传收款码（纯 DB 写），再申请超大整额 → 400「余额不足」（校验在扣币之前，不外呼）。"""
        self.ok(self.client.post("/api/withdraw/qrcode", json_body={
            "channel": "wechat", "imageUrl": "https://harness.local/qr.png",
        }, token=self.token))

        resp = self.client.post("/api/withdraw/apply", json_body={
            "coinAmount": 99000000, "channel": "wechat",
        }, token=self.token)
        self.assert_code(resp, 400, 400, "余额不足")

    def test_notify_without_valid_signature_fails(self):
        """伪造签名的 Vmq 回调 → 纯文本 "fail"（不是 ApiResponse JSON）。"""
        resp = self.client.post(
            "/api/withdraw/notify?payId=harness-x&type=2&price=1&reallyPrice=1&sign=bad")
        self.assertEqual(resp.status, 200, resp)
        self.assertEqual(resp.raw.strip(), "fail")
