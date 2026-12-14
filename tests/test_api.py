import json
import os
import tempfile
import unittest

STATE = {
    "node": "phb-test",
    "updated": 1.0,
    "global": {"nodes": 2, "coherence": 0.9, "energy": 0.7,
               "temporal_resonance": 0.1, "voxel_integrity": 100.0},
    "nodes": {"phb-a": {"coherence": 0.9, "geo": {"lat": 1.0, "lon": 2.0}}},
    "pages": [{"page_id": "p1", "insight": "A test insight."}],
}


class ApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
        json.dump(STATE, cls.tmp)
        cls.tmp.close()
        os.environ["PHB_STATE"] = cls.tmp.name
        os.environ["PHB_ENGINE_LOG"] = cls.tmp.name

        from fastapi.testclient import TestClient

        import importlib

        import main as api_main

        importlib.reload(api_main)
        cls.client = TestClient(api_main.app)

    def test_health(self):
        r = self.client.get("/health")
        self.assertEqual(r.status_code, 200)
        self.assertEqual(r.json()["status"], "online")

    def test_global_state(self):
        data = self.client.get("/api/global_state").json()
        self.assertEqual(data["global"]["nodes"], 2)
        self.assertIn("iron_dome", data)

    def test_insight(self):
        self.assertEqual(self.client.get("/api/insight").json()["insight"], "A test insight.")

    def test_websocket_pushes_state(self):
        with self.client.websocket_connect("/ws") as ws:
            first = ws.receive_json()
            self.assertIn("global", first)


if __name__ == "__main__":
    unittest.main()
