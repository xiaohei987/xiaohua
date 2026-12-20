"""公共配置端点（匿名放行 /api/config/**）：练习阈值与数学练习年级开关。"""

from xharness.base import AnonymousTest


class PublicConfigTest(AnonymousTest):

    def test_practice_thresholds_keys(self):
        data = self.ok(self.client.get("/api/config/practice-thresholds"))
        self.assert_keys(
            data,
            "recite_accuracy_threshold",
            "practice_accuracy_threshold",
            "math_calc_accuracy_threshold",
            "challenge_accuracy_threshold",
        )

    def test_math_calc_grades_switches(self):
        data = self.ok(self.client.get("/api/config/math-calc-grades"))
        self.assert_keys(data, "7", "8", "9")
        for value in data.values():
            self.assertIsInstance(value, bool)
