"""小银行：账户概览与流水分页查询（只读，不存不取）。"""

from xharness.base import BackendTest


class BankQueryTest(BackendTest):

    def test_account_overview(self):
        data = self.ok(self.client.get("/api/bank/account", token=self.token))
        self.assert_keys(
            data,
            "currentBalance", "fixedBalance",
            "currentInterest", "fixedInterest",
            "totalAssets",
        )

    def test_transactions_page(self):
        data = self.ok(self.client.get("/api/bank/transactions?page=1&size=5", token=self.token))
        self.assert_keys(data, "list", "total", "page", "size")
        self.assertIsInstance(data["list"], list)
