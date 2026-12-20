"""历史/地理/政治/生物四科背诵：进度、判分阈值设置与背诵点列表的读接口结构。

四科 Controller 同构（/api/{subject}-recite），列表允许为空（环境未导入种子时），
只断言结构与状态码，不断言数据量。
"""

from xharness.base import BackendTest

SUBJECTS = ("history", "geography", "politics", "biology")


class ReciteBrowseTest(BackendTest):

    def test_progress_settings_points_for_all_subjects(self):
        for subject in SUBJECTS:
            with self.subTest(subject=subject):
                base = f"/api/{subject}-recite"

                progress = self.ok(self.client.get(f"{base}/progress", token=self.token))
                self.assert_keys(
                    progress, "total", "learning", "graduated", "learnedToday", "reviewedToday")

                settings = self.ok(self.client.get(f"{base}/settings", token=self.token))
                self.assert_keys(
                    settings,
                    "dailyNew", "fillThreshold", "reciteThreshold",
                    "dictationThreshold", "displaySeconds")

                points = self.ok(self.client.get(f"{base}/points?page=1&size=5", token=self.token))
                self.assert_keys(points, "total", "list")
                self.assertIsInstance(points["list"], list)
