"""联调用例基类与断言辅助。"""

import unittest

from . import fixture


class AssertionsMixin:
    def ok(self, result):
        """断言 HTTP 200 且业务 code=200，返回 data。"""
        self.assertEqual(result.status, 200, result)
        self.assertEqual(result.code, 200, result)
        return result.data

    def assert_code(self, result, status, code, msg_contains=None):
        """断言 HTTP 状态码与业务 code，可选断言 msg 包含某段文案。"""
        self.assertEqual(result.status, status, result)
        self.assertEqual(result.code, code, result)
        if msg_contains:
            self.assertIn(msg_contains, result.msg or "", result)

    def assert_keys(self, obj, *keys):
        """断言 obj 是 dict 且包含全部给定键。"""
        self.assertIsInstance(obj, dict, obj)
        for key in keys:
            self.assertIn(key, obj, obj)


class BackendTest(AssertionsMixin, unittest.TestCase):
    """需要登录态的用例基类：自动共享本轮唯一的联调账号与 token。"""

    @classmethod
    def setUpClass(cls):
        cls.account = fixture.ensure_account()
        cls.client = fixture.client()
        cls.token = cls.account["token"]


class AnonymousTest(AssertionsMixin, unittest.TestCase):
    """匿名用例基类：只拿 client，不注册账号。"""

    @classmethod
    def setUpClass(cls):
        cls.client = fixture.client()
