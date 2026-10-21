"""课文闯关目录链路：课本 → 单元 → 课文 下钻，以及「课文不存在」的已知边界行为。"""

from xharness.base import BackendTest


class ChallengeBrowseTest(BackendTest):

    def test_lesson_not_found_returns_200_with_code_404(self):
        """已知边界：课文不存在时 HTTP 200 + body code=404（ApiResponse.fail 直返）。"""
        resp = self.client.get("/api/challenge/lessons/no-such-lesson", token=self.token)
        self.assertEqual(resp.status, 200, resp)
        self.assertEqual(resp.code, 404, resp)

    def test_textbook_tree_drilldown(self):
        """7 年级语文：课本列表 → 首课本单元 → 首单元课文，逐层下钻结构一致。"""
        books = self.ok(self.client.get("/api/challenge/textbooks/7/chinese", token=self.token))
        self.assertIsInstance(books, list)
        if not books:
            self.skipTest("环境未导入 7 年级语文课本数据")
        self.assertIn("bookId", books[0])

        units = self.ok(self.client.get(f"/api/challenge/units/{books[0]['bookId']}", token=self.token))
        self.assertIsInstance(units, list)
        if units:
            lessons = self.ok(self.client.get(
                f"/api/challenge/lessons/unit/{units[0]['unitId']}", token=self.token))
            self.assertIsInstance(lessons, list)
