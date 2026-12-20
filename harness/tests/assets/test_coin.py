"""金币：余额与流水分页查询（只读）。"""

from xharness.base import BackendTest


class CoinQueryTest(BackendTest):

    def test_balance(self):
        data = self.ok(self.client.get("/api/coins/balance", token=self.token))
        self.assert_keys(data, "balance")
        self.assertIsInstance(data["balance"], int)

    def test_transactions_page(self):
        data = self.ok(self.client.get("/api/coins/transactions?page=1&size=5", token=self.token))
        self.assert_keys(data, "list", "total", "page", "size")
        self.assertIsInstance(data["list"], list)
