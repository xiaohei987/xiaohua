"""管理员接口越权防护：普通用户角色不得进入 /api/admin/**。

管理员校验在各 Admin Controller 内部 checkAdmin() 抛 BusinessException(403)，
响应是 HTTP 403 + JSON {code:403, msg:"无权限访问"}（与 Security 链的非 JSON 403 不同）。
"""

from xharness.base import BackendTest


class AdminGuardTest(BackendTest):

    def test_admin_coin_settings_rejects_normal_user(self):
        resp = self.client.get("/api/admin/coin-settings", token=self.token)
        self.assert_code(resp, 403, 403, "无权限")
