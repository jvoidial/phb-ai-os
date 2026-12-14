import os
import tempfile
import unittest

import main as api_main


class SymbolicApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
        cls.tmp.write("{}")
        cls.tmp.close()
        os.environ["PHB_STATE"] = cls.tmp.name
        from fastapi.testclient import TestClient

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


if __name__ == "__main__":
    unittest.main()
