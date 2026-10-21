"""冒烟测试：后端存活与匿名公共端点（放行名单内的 /api/config、/api/app）。"""

from xharness.base import AnonymousTest


class SmokeTest(AnonymousTest):

    def test_backend_alive(self):
        """匿名访问公共配置端点，证明后端已启动且响应契约正常。"""
        resp = self.client.get("/api/config/practice-thresholds")
        self.assertEqual(resp.status, 200, resp)
        self.assertEqual(resp.code, 200, resp)

    def test_app_version_endpoint_reachable_anonymously(self):
        """版本端点匿名可达；库中暂无版本记录时返回 code=404 也算存活。"""
        resp = self.client.get("/api/app/version")
        self.assertEqual(resp.status, 200, resp)
        self.assertIn(resp.code, (200, 404), resp)
