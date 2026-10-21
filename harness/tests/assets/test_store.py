"""商店：道具库存与生效中效果（只读，不购买不使用）。"""

from xharness.base import BackendTest


class StoreQueryTest(BackendTest):

    def test_inventory_and_active_effects(self):
        inventory = self.ok(self.client.get("/api/store/inventory", token=self.token))
        self.assertIsInstance(inventory, list)

        effects = self.ok(self.client.get("/api/store/active-effects", token=self.token))
        self.assertIsInstance(effects, list)
