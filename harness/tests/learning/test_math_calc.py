"""数学计算练习：题库学期与题目只读端点 + 出题参数校验。

AI 红线：POST /api/math-calc/generate 合法年级会调外部 AI 出题，
联调只打非法年级的 400 分支。
"""

from xharness.base import BackendTest


class MathCalcTest(BackendTest):

    def test_grade_semesters_and_problems(self):
        semesters = self.ok(self.client.get("/api/math-calc/grade-semesters", token=self.token))
        self.assertIsInstance(semesters, list)
        available = [g for g in semesters if g.get("isAvailable")]
        if available:
            problems = self.ok(self.client.get(
                f"/api/math-calc/problems/{available[0]['gradeSemester']}", token=self.token))
            self.assertIsInstance(problems, list)

    def test_generate_rejects_invalid_grade(self):
        resp = self.client.post("/api/math-calc/generate",
                                json_body={"grade": "abc"}, token=self.token)
        self.assert_code(resp, 400, 400)
