import json
import os
import sys
import tempfile
import unittest

API_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "phb-api")
sys.path.insert(0, API_DIR)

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

    def test_pwa_assets(self):
        for path in ("/manifest.webmanifest", "/sw.js", "/icon.svg"):
            self.assertEqual(self.client.get(path).status_code, 200, path)


class AuthTests(unittest.TestCase):
    def setUp(self):
        import main as api

        self.api = api
        self.old = (api.AUTH_TOKEN, api.AUTH_USER, api.AUTH_PASS, api.AUTH_ENABLED)

    def tearDown(self):
        self.api.AUTH_TOKEN, self.api.AUTH_USER, self.api.AUTH_PASS, self.api.AUTH_ENABLED = self.old

    def test_disabled_allows_all(self):
        self.api.AUTH_ENABLED = False
        self.assertTrue(self.api.authorized({}, "/api/global_state"))

    def test_bearer_token(self):
        self.api.AUTH_TOKEN, self.api.AUTH_ENABLED = "s3cret", True
        self.assertFalse(self.api.authorized({}, "/api/global_state"))
        self.assertTrue(self.api.authorized({"authorization": "Bearer s3cret"}, "/api/x"))
        self.assertFalse(self.api.authorized({"authorization": "Bearer wrong"}, "/api/x"))
        self.assertTrue(self.api.authorized({}, "/health"))
        self.assertTrue(self.api.authorized({}, "/manifest.webmanifest"))

    def test_query_token_for_websocket(self):
        self.api.AUTH_TOKEN, self.api.AUTH_ENABLED = "s3cret", True
        self.assertTrue(self.api.authorized({}, "/ws", "s3cret"))
        self.assertFalse(self.api.authorized({}, "/ws", "nope"))

    def test_basic_auth(self):
        import base64

        self.api.AUTH_TOKEN, self.api.AUTH_USER, self.api.AUTH_PASS = "", "u", "p"
        self.api.AUTH_ENABLED = True
        good = "Basic " + base64.b64encode(b"u:p").decode()
        bad = "Basic " + base64.b64encode(b"u:q").decode()
        self.assertTrue(self.api.authorized({"authorization": good}, "/api/x"))
        self.assertFalse(self.api.authorized({"authorization": bad}, "/api/x"))


class GeoMiddlewareTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        with open(os.path.join(self.tmp.name, "ru.txt"), "w", encoding="utf-8") as fh:
            fh.write("203.0.113.0/24\n")
        self.keys = (
            "PHB_GEOIP_DIR", "PHB_GEO_BLOCK", "PHB_GEO_BLOCK_COUNTRIES",
            "PHB_TRUST_PROXY", "PHB_TRUSTED_PROXIES", "PHB_BLOCKLIST",
        )
        self.saved = {key: os.environ.get(key) for key in self.keys}
        os.environ.update({
            "PHB_GEOIP_DIR": self.tmp.name,
            "PHB_GEO_BLOCK": "1",
            "PHB_GEO_BLOCK_COUNTRIES": "RU,IR",
            "PHB_TRUST_PROXY": "1",
            "PHB_TRUSTED_PROXIES": "testclient",
            "PHB_BLOCKLIST": os.path.join(self.tmp.name, "blocked.txt"),
        })
        try:
            from phbsec import geoip
        except ModuleNotFoundError:
            self.skipTest("phbsec not installed (optional security repo)")

        geoip.clear_cache()
        from fastapi.testclient import TestClient

        import main as api_main

        self.client = TestClient(api_main.app)

    def tearDown(self):
        try:
            from phbsec import geoip
        except ModuleNotFoundError:
            self.skipTest("phbsec not installed (optional security repo)")

        geoip.clear_cache()
        for key, value in self.saved.items():
            if value is None:
                os.environ.pop(key, None)
            else:
                os.environ[key] = value
        self.tmp.cleanup()

    def test_blocked_country_client_gets_403(self):
        response = self.client.get("/api/global_state", headers={"X-Forwarded-For": "203.0.113.9"})
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.json()["error"], "geo_blocked")

    def test_allowed_country_client_gets_200(self):
        response = self.client.get("/api/global_state", headers={"X-Forwarded-For": "8.8.8.8"})
        self.assertEqual(response.status_code, 200)


if __name__ == "__main__":
    unittest.main()
