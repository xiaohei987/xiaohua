"""AI 老师对话：会话增删查 + 发消息守卫。

AI 红线：发非空消息会同步调用外部 AI 网关，联调只打「空消息」与
「会话不存在」两个不触发 AI 的分支。
"""

from xharness.base import BackendTest


class ChatConversationTest(BackendTest):

    def test_conversation_crud_and_message_guard(self):
        # 创建会话
        conv = self.ok(self.client.post(
            "/api/chat/conversations", json_body={"title": "联调测试"}, token=self.token))
        conversation_id = conv["conversationId"]

        # 列表可见、消息列表为空数组
        conversations = self.ok(self.client.get("/api/chat/conversations", token=self.token))
        self.assertTrue(any(c.get("conversationId") == conversation_id for c in conversations))
        messages = self.ok(self.client.get(
            f"/api/chat/conversations/{conversation_id}/messages", token=self.token))
        self.assertIsInstance(messages, list)

        # 已知怪癖：空消息在 controller 内 ApiResponse.fail(400) 直返 → HTTP 200 + body code=400
        resp = self.client.post(
            f"/api/chat/conversations/{conversation_id}/messages",
            json_body={"content": "  "}, token=self.token)
        self.assertEqual(resp.status, 200, resp)
        self.assertEqual(resp.code, 400, resp)
        self.assertIn("不能为空", resp.msg or "", resp)

        # 不存在的会话发消息 → 404（AI 之前就返回，不产生外呼）
        resp = self.client.post(
            "/api/chat/conversations/no-such-conversation/messages",
            json_body={"content": "hi"}, token=self.token)
        self.assert_code(resp, 404, 404)

        # 删除会话
        self.ok(self.client.delete(
            f"/api/chat/conversations/{conversation_id}", token=self.token))
        conversations = self.ok(self.client.get("/api/chat/conversations", token=self.token))
        self.assertFalse(any(c.get("conversationId") == conversation_id for c in conversations))
