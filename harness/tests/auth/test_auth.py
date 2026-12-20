"""认证链路：注册 / 登录 / 重置密码 / JWT 鉴权边界。

密码一律运行时生成一次性随机值，不落任何真实凭据。
限流预算（同 IP+路径）：本轮注册调用 ≤3 次（上限 5 次/分）、登录调用 ≤6 次（上限 10 次/分），
请勿在一分钟内重复跑多轮。
"""

import time

from xharness import fixture
from xharness.base import BackendTest


class AuthFlowTest(BackendTest):

    def test_register_duplicate_username(self):
        """用已有用户名注册 → 400「账号已存在」。"""
        resp = self.client.post("/api/auth/register", json_body={
            "username": self.account["username"],
            "password": fixture.generate_password(),
            "phone": "17900000000",
            "realName": "联调测试",
        })
        self.assert_code(resp, 400, 400, "已存在")

    def test_register_rejects_weak_password(self):
        """纯数字密码不满足「必须同时含字母和数字」→ 400。"""
        resp = self.client.post("/api/auth/register", json_body={
            "username": "9" + str(int(time.time() * 1000))[-11:],
            "password": fixture.generate_digit_password(),
            "phone": "17912345678",
            "realName": "联调测试",
        })
        self.assert_code(resp, 400, 400)

    def test_login_success_returns_token_and_user(self):
        """正确账密登录 → 200，data 带 token 和当前用户信息。"""
        resp = self.client.post("/api/auth/login", json_body={
            "username": self.account["username"],
            "password": self.account["password"],
        })
        data = self.ok(resp)
        self.assertTrue(data["token"])
        self.assertEqual(data["user"]["username"], self.account["username"])

    def test_login_wrong_password(self):
        """密码错误 → 401「账号或密码错误」。"""
        wrong = fixture.generate_password()
        self.assertNotEqual(wrong, self.account["password"])
        resp = self.client.post("/api/auth/login", json_body={
            "username": self.account["username"],
            "password": wrong,
        })
        self.assert_code(resp, 401, 401, "账号或密码错误")

    def test_protected_endpoint_rejects_missing_token(self):
        """无 token 访问受保护接口 → Spring Security 403，body 非 JSON。"""
        resp = self.client.get("/api/tasks/today")
        self.assertEqual(resp.status, 403, resp)
        self.assertIsNone(resp.code)

    def test_protected_endpoint_rejects_garbage_token(self):
        """伪造 token → 同样被 Security 链拒绝（403，body 非 JSON）。"""
        resp = self.client.get("/api/tasks/today", token="garbage.token.here")
        self.assertEqual(resp.status, 403, resp)
        self.assertIsNone(resp.code)

    def test_reset_password_full_flow(self):
        """重置密码全流程：错误名字 400 → 重置成功 → 旧密码 401 / 新密码可登录 → 恢复原密码。"""
        acc = self.account
        new_password = fixture.generate_password()
        self.assertNotEqual(new_password, acc["password"])

        # 三因子（账号+名字+手机号）不匹配 → 400
        resp = self.client.post("/api/auth/reset-password", json_body={
            "username": acc["username"], "realName": "错误的名字",
            "phone": acc["phone"], "newPassword": new_password,
        })
        self.assert_code(resp, 400, 400, "不匹配")

        # 正确三因子重置 → 200
        resp = self.client.post("/api/auth/reset-password", json_body={
            "username": acc["username"], "realName": acc["realName"],
            "phone": acc["phone"], "newPassword": new_password,
        })
        self.ok(resp)

        # 旧密码失效、新密码可登录
        resp = self.client.post("/api/auth/login", json_body={
            "username": acc["username"], "password": acc["password"]})
        self.assert_code(resp, 401, 401)
        resp = self.client.post("/api/auth/login", json_body={
            "username": acc["username"], "password": new_password})
        self.ok(resp)

        # 恢复原密码并刷新缓存 token，保证后续模块与重复运行不受影响
        resp = self.client.post("/api/auth/reset-password", json_body={
            "username": acc["username"], "realName": acc["realName"],
            "phone": acc["phone"], "newPassword": acc["password"],
        })
        self.ok(resp)
        fixture.fresh_login(acc["username"], acc["password"])
