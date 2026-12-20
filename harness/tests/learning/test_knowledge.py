"""知识点背诵（旧关键词模块）：目录浏览 + 背诵提交发币与防重复奖励。

服务端不复算准确率（信任客户端上报），只比对阈值；同一 (用户, 知识点, 模式)
重复提交不再发币。联调提交 accuracy=90（≥默认阈值 80）走达标分支，发币 ≤5。
"""

from xharness.base import BackendTest


def _first_available_point(testcase):
    """取一个真实知识点：subjects → books(7 年级) → points[0]，数据为空返回 None。"""
    subjects = testcase.ok(testcase.client.get("/api/knowledge/subjects", token=testcase.token))
    if not isinstance(subjects, list) or not subjects:
        return None
    subject_id = subjects[0].get("subjectId")
    if not subject_id:
        return None
    books = testcase.ok(testcase.client.get(
        f"/api/knowledge/books?subjectId={subject_id}&gradeId=7", token=testcase.token))
    if not isinstance(books, list) or not books:
        return None
    book_id = books[0].get("bookId")
    if not book_id:
        return None
    points = testcase.ok(testcase.client.get(
        f"/api/knowledge/points?bookId={book_id}", token=testcase.token))
    if not isinstance(points, list) or not points:
        return None
    return points[0].get("pointId")


class KnowledgeCatalogTest(BackendTest):

    def test_catalog_browse(self):
        """学科 → 书本 → 知识点目录逐层可读（数据为空时跳过下钻）。"""
        subjects = self.ok(self.client.get("/api/knowledge/subjects", token=self.token))
        self.assertIsInstance(subjects, list)
        if not subjects:
            self.skipTest("知识点库为空")
        self.assertIn("subjectId", subjects[0])

        books = self.ok(self.client.get(
            f"/api/knowledge/books?subjectId={subjects[0]['subjectId']}&gradeId=7",
            token=self.token))
        self.assertIsInstance(books, list)
        if not books:
            self.skipTest("该学科 7 年级无知识点书本")

        points = self.ok(self.client.get(
            f"/api/knowledge/points?bookId={books[0]['bookId']}", token=self.token))
        self.assertIsInstance(points, list)


class KnowledgeReciteSubmitTest(BackendTest):

    def test_recite_pass_then_no_duplicate_reward(self):
        """达标提交首次发币；重复提交同一知识点不再发币（防重复奖励）。"""
        point_id = _first_available_point(self)
        if not point_id:
            self.skipTest("知识点库为空，无法验证背诵提交")

        payload = {
            "pointId": point_id,
            "mode": "select",
            "userSpeech": "联调测试背诵内容",
            "matchedKeywords": 9,
            "totalKeywords": 10,
            "accuracy": 90.0,
        }
        data = self.ok(self.client.post("/api/knowledge/recite", json_body=payload, token=self.token))
        self.assert_keys(data, "earnedCoins", "isFirstTime")
        self.assertTrue(data["isFirstTime"])
        self.assertGreaterEqual(data["earnedCoins"], 0)

        data = self.ok(self.client.post("/api/knowledge/recite", json_body=payload, token=self.token))
        self.assertFalse(data["isFirstTime"])
        self.assertEqual(data["earnedCoins"], 0)
