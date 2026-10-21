"""防作弊监考会话：创建 / 违规上报 / 达上限终止 / 放弃。

企微红线：学生绑定了监考人（proctor）时每次违规都会异步推企业微信。
联调账号是新注册的普通用户、从未绑定监考人，事件通知为 skipped，零外呼。
"""

import uuid

from xharness.base import BackendTest


class AntiCheatSessionTest(BackendTest):

    def _first_history_point_id(self):
        """从历史背诵点列表取一个真实 pointId（会话必须挂在一个四科知识点上）。"""
        data = self.ok(self.client.get("/api/history-recite/points?page=1&size=1", token=self.token))
        items = data.get("list") or []
        if not items:
            return None
        point = items[0].get("point") or items[0]
        return point.get("id") or point.get("pointId")

    def test_session_lifecycle(self):
        point_id = self._first_history_point_id()
        if not point_id:
            self.skipTest("历史背诵点为空，无法创建监考会话")

        # 非四科学科 → 400
        resp = self.client.post("/api/anti-cheat/sessions",
                                json_body={"subject": "math", "pointId": point_id},
                                token=self.token)
        self.assert_code(resp, 400, 400)

        # 创建会话
        session = self.ok(self.client.post("/api/anti-cheat/sessions",
                                           json_body={"subject": "history", "pointId": point_id},
                                           token=self.token))
        session_id = session["sessionId"]
        self.assertEqual(session["status"], "active")
        max_violations = int(session.get("maxViolations") or 3)

        # 非法事件类型 → 400
        resp = self.client.post(f"/api/anti-cheat/sessions/{session_id}/events",
                                json_body={"eventId": "harness-bad", "eventType": "bad_type"},
                                token=self.token)
        self.assert_code(resp, 400, 400)

        # 连续上报切屏直至达到上限 → 会话 terminated
        # 注意：event_id 列长度有限，后端不做长度校验，超长会 500（见 docs/harness-tests.md 已知怪癖），
        # 这里用短随机 ID。
        last = None
        for i in range(max_violations):
            last = self.ok(self.client.post(
                f"/api/anti-cheat/sessions/{session_id}/events",
                json_body={"eventId": f"hne{i}{uuid.uuid4().hex[:8]}", "eventType": "app_switch"},
                token=self.token))
        self.assertTrue(last.get("terminated"), last)

        # 已终止会话再上报 → 409
        resp = self.client.post(
            f"/api/anti-cheat/sessions/{session_id}/events",
            json_body={"eventId": f"hnea{uuid.uuid4().hex[:8]}", "eventType": "app_switch"},
            token=self.token)
        self.assert_code(resp, 409, 409)

        # 第二个会话可正常放弃
        second = self.ok(self.client.post(
            "/api/anti-cheat/sessions",
            json_body={"subject": "history", "pointId": point_id}, token=self.token))
        self.ok(self.client.post(
            f"/api/anti-cheat/sessions/{second['sessionId']}/abandon", token=self.token))

        # 不存在的会话上报事件 → 404
        resp = self.client.post("/api/anti-cheat/sessions/no-such-session/events",
                                json_body={"eventId": "x", "eventType": "app_switch"},
                                token=self.token)
        self.assert_code(resp, 404, 404)
