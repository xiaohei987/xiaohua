"""每日任务链路：任务总览 / 专注时长上报 / 截图打卡。

截图打卡成功会发少量金币并落库（联调账号内，安全）；打卡通知只发给
绑定了通知人的用户，联调账号未绑定，不会触发企业微信外呼。
"""

from xharness.base import BackendTest

# 1x1 透明 PNG（后端打卡只做扩展名白名单校验，不解析图片内容）
PNG_1X1 = bytes.fromhex(
    "89504e470d0a1a0a0000000d4948445200000001000000010806000000"
    "1f15c4890000000d49444154789c63f8cfc0f01f0005050200d48da69e"
    "0000000049454e44ae426082"
)


class TaskOverviewTest(BackendTest):

    def test_today_structure(self):
        """任务总览包含日/周任务、进度与艾宾浩斯板块。"""
        data = self.ok(self.client.get("/api/tasks/today", token=self.token))
        self.assert_keys(
            data,
            "daily", "weekly", "dailyProgress", "weeklyProgress",
            "ebbinghaus", "ebbinghausProgress", "lastRefresh",
        )
        self.assert_keys(data["dailyProgress"], "completed", "total")

    def test_checkin_today_both_types(self):
        """不带 type 返回 duolingo / beiwords 两个打卡位。"""
        data = self.ok(self.client.get("/api/tasks/checkin/today", token=self.token))
        self.assert_keys(data, "duolingo", "beiwords")
        self.assert_keys(data["duolingo"], "checkedIn", "rewardCoins")

    def test_checkin_today_single_type(self):
        """type=duolingo 返回单个打卡位结构。"""
        data = self.ok(self.client.get("/api/tasks/checkin/today?type=duolingo", token=self.token))
        self.assert_keys(data, "checkedIn", "rewardCoins")

    def test_report_study_time(self):
        """study_time 事件：正值记录推进，非正值静默忽略，两者都应 200。"""
        resp = self.client.post("/api/tasks/report",
                                json_body={"eventType": "study_time", "value": 60},
                                token=self.token)
        self.ok(resp)
        resp = self.client.post("/api/tasks/report",
                                json_body={"eventType": "study_time", "value": 0},
                                token=self.token)
        self.ok(resp)


class TaskScreenshotCheckinTest(BackendTest):

    def test_screenshot_checkin_flow(self):
        """截图打卡：无效类型 400 → 上传成功发奖 → 重复打卡 400「今日已打卡」。"""
        # 无效打卡类型
        resp = self.client.post_multipart(
            "/api/tasks/checkin/screenshot",
            fields={"type": "invalid"},
            files={"file": ("checkin.png", PNG_1X1, "image/png")},
            token=self.token,
        )
        self.assert_code(resp, 400, 400, "无效的打卡类型")

        # 有效上传（duolingo 位）
        resp = self.client.post_multipart(
            "/api/tasks/checkin/screenshot",
            fields={"type": "duolingo"},
            files={"file": ("checkin.png", PNG_1X1, "image/png")},
            token=self.token,
        )
        data = self.ok(resp)
        self.assertTrue(data["checkedIn"])
        self.assertIsInstance(data["rewardCoins"], int)
        self.assertTrue(str(data["screenshotUrl"]).startswith("/api/file/download/"))

        # 同一天重复打卡被拒
        resp = self.client.post_multipart(
            "/api/tasks/checkin/screenshot",
            fields={"type": "duolingo"},
            files={"file": ("checkin.png", PNG_1X1, "image/png")},
            token=self.token,
        )
        self.assert_code(resp, 400, 400, "今日已打卡")
