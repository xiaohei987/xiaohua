"""错题本链路：手工录入 / 统计与列表 / 删除 / 训练会话守卫。

AI 红线：POST /api/wrong-questions/training 对有错题的学科会调外部 AI 出题，
联调只用「零错题学科」打 400 错误分支，绝不启动真实训练。
"""

from xharness.base import BackendTest

KNOWN_SUBJECTS = ("chinese", "math", "english", "history", "geography", "politics", "biology")


class WrongQuestionTest(BackendTest):

    def test_manual_crud_and_training_guard(self):
        body = {
            "questionContent": "联调测试错题：一年的第 100 天是几月几日？",
            "correctAnswer": "4月10日",
            "userAnswer": "4月9日",
            "subjectId": "chinese",
            "sourceType": "harness",
            "sourceId": "h1",
        }
        self.ok(self.client.post("/api/wrong-questions", json_body=body, token=self.token))

        # 统计与列表能看到刚录入的错题
        stats = self.ok(self.client.get("/api/wrong-questions/stats", token=self.token))
        self.assertGreaterEqual(int(stats.get("chinese", 0)), 1)
        wrong_list = self.ok(self.client.get(
            "/api/wrong-questions/list?subjectId=chinese&page=1&size=10", token=self.token))
        mine = [q for q in wrong_list if q.get("questionContent") == body["questionContent"]]
        self.assertTrue(mine, "列表中未找到刚录入的错题")

        # 零错题学科启动训练 → 400「该学科暂无错题」（不触发 AI 出题）
        empty_subject = next((s for s in KNOWN_SUBJECTS if not stats.get(s)), None)
        if empty_subject:
            resp = self.client.post("/api/wrong-questions/training",
                                    json_body={"subjectId": empty_subject}, token=self.token)
            self.assert_code(resp, 400, 400, "暂无错题")

        # 不存在的训练会话 → 404
        resp = self.client.get("/api/wrong-questions/training/no-such-session", token=self.token)
        self.assert_code(resp, 404, 404)

        # 清理自己录入的错题
        for question in mine:
            self.ok(self.client.delete(
                f"/api/wrong-questions/{question['id']}", token=self.token))
        stats_after = self.ok(self.client.get("/api/wrong-questions/stats", token=self.token))
        if stats_after.get("chinese") is not None:
            self.assertEqual(int(stats_after["chinese"]), int(stats.get("chinese")) - len(mine))
