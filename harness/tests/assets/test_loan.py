"""借款链路：额度信息只读 + 申请借款参数校验（错误分支）。

外部服务红线：/apply 通过全部校验后会写库并外呼 Vmq 建单 + 企业微信通知。
联调只打渠道/期限/金额三类参数错误——它们在校验链最前端返回 400，
不写库、不外呼。
"""

from xharness.base import BackendTest


class LoanGuardTest(BackendTest):

    def test_info_structure(self):
        data = self.ok(self.client.get("/api/loan/info", token=self.token))
        self.assert_keys(data, "creditLimit", "usedLimit", "available", "activeLoans", "canApply")

    def test_loans_page(self):
        data = self.ok(self.client.get("/api/loan/loans?page=1&size=5", token=self.token))
        self.assertIsInstance(data, dict)

    def test_apply_rejects_alipay_channel(self):
        resp = self.client.post("/api/loan/apply", json_body={
            "principal": 1, "termDays": 7, "channel": "alipay",
        }, token=self.token)
        self.assert_code(resp, 400, 400, "支付宝")

    def test_apply_rejects_invalid_term(self):
        resp = self.client.post("/api/loan/apply", json_body={
            "principal": 1, "termDays": 0, "channel": "wechat",
        }, token=self.token)
        self.assert_code(resp, 400, 400)

    def test_apply_rejects_zero_principal(self):
        resp = self.client.post("/api/loan/apply", json_body={
            "principal": 0, "termDays": 7, "channel": "wechat",
        }, token=self.token)
        self.assert_code(resp, 400, 400)
