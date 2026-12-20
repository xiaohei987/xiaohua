"""古诗进度上报：古诗库与判分在前端本地，后端只承接进度同步。

POST /api/progress/poem 纯写库、不发币；GET /api/progress/sync 读回验证往返一致。
"""

import time

from xharness.base import BackendTest


class PoemProgressTest(BackendTest):

    def test_poem_progress_roundtrip(self):
        poem_id = "harness-poem-" + str(int(time.time() * 1000))[-8:]

        self.ok(self.client.post("/api/progress/poem", json_body={
            "poemId": poem_id, "type": "recite", "accuracy": 90,
        }, token=self.token))

        data = self.ok(self.client.get("/api/progress/sync", token=self.token))
        self.assert_keys(data, "lessons", "poems", "knowledgePoints")
        hit = [p for p in data["poems"] if str(p.get("poemId")) == poem_id]
        self.assertTrue(hit, f"sync 未读回刚上报的古诗进度: {data['poems']}")
        self.assertGreaterEqual(hit[0].get("accuracy", 0), 90)
