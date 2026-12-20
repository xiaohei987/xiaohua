"""考试链路：只读端点 + 固定卷完整答题流程（本地判分，零 AI 调用）。

AI 红线（见 docs/harness-tests.md）：
- 绝不打 POST /api/exam/generate（随机组卷走外部 AI）；
- 固定卷流程挑非数学学科（数学图形题会在后台异步预热 AI 生图）；
- 只作答选择题（questionType=1，本地比对判分），主观题不作答 →
  /finish 的 AI 批改队列为空，整条链路不外呼。
"""

from xharness.base import BackendTest


class ExamReadTest(BackendTest):

    def test_subjects_history_ongoing(self):
        """学科列表 / 考试历史 / 进行中考试三个只读端点结构正常。"""
        subjects = self.ok(self.client.get("/api/exam/subjects", token=self.token))
        self.assertIsInstance(subjects, list)

        history = self.ok(self.client.get("/api/exam/history", token=self.token))
        self.assertIsInstance(history, list)

        ongoing = self.ok(self.client.get("/api/exam/ongoing", token=self.token))
        self.assert_keys(ongoing, "hasOngoing")

    def test_paper_not_found(self):
        resp = self.client.get("/api/exam/papers/99999", token=self.token)
        self.assert_code(resp, 404, 404, "试卷不存在")


class ExamFixedPaperFlowTest(BackendTest):

    def test_fixed_paper_start_submit_finish(self):
        """固定卷：开考 → 答选择题（用已知正确答案验证判分）→ 交卷结算 → 历史可查。"""
        subjects = self.ok(self.client.get("/api/exam/subjects", token=self.token))
        candidates = [s for s in subjects if str(s.get("subjectId")) != "math"]
        if not candidates:
            self.skipTest("无非数学学科试卷，跳过固定卷流程（避免数学配图后台 AI 预热）")

        papers = self.ok(self.client.get(
            f"/api/exam/papers?subjectId={candidates[0]['subjectId']}", token=self.token))
        if not papers:
            self.skipTest(f"学科 {candidates[0]['subjectId']} 暂无固定卷")
        paper_id = papers[0]["paperId"]

        detail = self.ok(self.client.get(f"/api/exam/papers/{paper_id}", token=self.token))
        questions = detail.get("questions") or []
        if not questions:
            self.skipTest("试卷没有题目")

        # 开考
        started = self.ok(self.client.post(
            "/api/exam/start", json_body={"paperId": paper_id}, token=self.token))
        result_id = started["resultId"]

        # 只答选择题：userAnswer 直接用题目自带 correctAnswer → 应判对
        choices = [q for q in questions if q.get("questionType") == 1][:3]
        for question in choices:
            answer = (question.get("correctAnswer") or "").strip()
            if not answer:
                continue
            data = self.ok(self.client.post("/api/exam/submit", json_body={
                "resultId": result_id,
                "questionId": question["questionId"],
                "userAnswer": answer,
                "answerTime": 5,
            }, token=self.token))
            self.assertTrue(data.get("isCorrect"), data)

        # 交卷结算（无主观题作答 → 本地判分，不触发 AI 批改）
        finished = self.ok(self.client.post(
            "/api/exam/finish", json_body={"resultId": result_id}, token=self.token))
        self.assertEqual(finished.get("status"), 1, finished)
        self.assertIn("accuracy", finished)

        # 历史与成绩单可查
        history = self.ok(self.client.get("/api/exam/history", token=self.token))
        self.assertTrue(any(str(h.get("resultId")) == str(result_id) for h in history))
        answers = self.ok(self.client.get(
            f"/api/exam/results/{result_id}/answers", token=self.token))
        self.assertIsInstance(answers, list)
