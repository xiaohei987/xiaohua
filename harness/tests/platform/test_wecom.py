"""学生端企业微信绑定（用户侧）：查看 wecom_userid / 通知人信息 / 绑定校验。

绑定是纯 DB 写、不调企业微信 API 验证；联调只打只读端点与空值错误分支，
不真正绑定（保持测试账号干净，避免影响其他模块对通知人的判断）。
"""

from xharness.base import BackendTest


class UserWeComTest(BackendTest):

    def test_my_wecom_profile_fields(self):
        data = self.ok(self.client.get("/api/user/wecom", token=self.token))
        self.assert_keys(data, "userId", "username", "realName", "wecomUserid")
        self.assertEqual(data["username"], self.account["username"])

    def test_notifier_info_structure(self):
        data = self.ok(self.client.get("/api/user/wecom/notifier", token=self.token))
        self.assert_keys(data, "wecomNotifier", "notifierCount", "notifierList")
        self.assertIsInstance(data["notifierList"], list)

    def test_bind_empty_userid_rejected(self):
        resp = self.client.put("/api/user/wecom", json_body={"wecomUserid": " "}, token=self.token)
        self.assert_code(resp, 400, 400, "不能为空")
