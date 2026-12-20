"""应用版本检查：/api/app/version 匿名端点（放行名单 /api/app/**）。"""

from xharness.base import AnonymousTest


class AppVersionTest(AnonymousTest):

    def test_version_endpoint(self):
        """匿名可达；有版本记录时返回版本字段，无记录时 code=404「暂无版本信息」。"""
        resp = self.client.get("/api/app/version")
        self.assertEqual(resp.status, 200, resp)
        if resp.code == 200:
            self.assert_keys(resp.data, "versionCode", "versionName", "downloadUrl")
        else:
            self.assertEqual(resp.code, 404, resp)
