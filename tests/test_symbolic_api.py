import importlib
import os
import sys
import tempfile
import unittest

API_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "phb-api")
sys.path.insert(0, API_DIR)


class SymbolicApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
        cls.tmp.write("{}")
        cls.tmp.close()
        os.environ["PHB_STATE"] = cls.tmp.name
        from fastapi.testclient import TestClient

        import main as api_main

        importlib.reload(api_main)
        cls.client = TestClient(api_main.app)

    @classmethod
    def tearDownClass(cls):
        os.unlink(cls.tmp.name)

    def test_catalog(self):
        response = self.client.get("/api/symbolic")
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["protocol"], "phb-symbolic")
        self.assertGreaterEqual(len(body["commands"]), 8)

    def test_vortex(self):
        response = self.client.get("/api/symbolic/vortex?seed=test")
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertTrue(body["ok"])
        self.assertIn("anchor", body)
        self.assertIn("portal", body)

    def test_classify(self):
        response = self.client.post(
            "/api/symbolic/classify", json={"text": "quantum healing and detox"}
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["label"], "not science")

    def test_unknown(self):
        response = self.client.post("/api/symbolic/not_a_command")
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.json()["ok"])

    def test_short_alias(self):
        response = self.client.get("/symbolic")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["protocol"], "phb-symbolic")

    def test_short_alias_command(self):
        response = self.client.post("/symbolic/classify", json={"text": "quantum healing"})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["label"], "not science")


if __name__ == "__main__":
    unittest.main()
