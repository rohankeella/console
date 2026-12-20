import sys
import unittest
from pathlib import Path

BACKEND_DIR = Path(__file__).resolve().parents[2] / "backend"
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

try:
    from fastapi.testclient import TestClient
    from main import app

    FASTAPI_AVAILABLE = True
except ImportError:
    TestClient = None  # type: ignore[assignment]
    app = None  # type: ignore[assignment]
    FASTAPI_AVAILABLE = False


@unittest.skipUnless(FASTAPI_AVAILABLE, "fastapi/httpx not installed in current Python environment")
class BackendApiTests(unittest.TestCase):
    def setUp(self) -> None:
        self.client = TestClient(app)

    def test_health_and_user_profile_flow(self) -> None:
        health = self.client.get("/health")
        self.assertEqual(health.status_code, 200)
        self.assertEqual(health.json(), {"status": "ok"})

        user_resp = self.client.post(
            "/api/v1/users",
            json={"username": "player1", "display_name": "Player One"},
        )
        self.assertEqual(user_resp.status_code, 201)
        user_id = user_resp.json()["id"]

        profile_resp = self.client.post(
            "/api/v1/profiles",
            json={
                "user_id": user_id,
                "name": "FPS Low Deadzone",
                "deadzone": 0.05,
                "sensitivity": 1.4,
                "response_curve": "exponential",
            },
        )
        self.assertEqual(profile_resp.status_code, 201)

        list_resp = self.client.get("/api/v1/profiles", params={"user_id": user_id})
        self.assertEqual(list_resp.status_code, 200)
        profiles = list_resp.json()
        self.assertEqual(len(profiles), 1)
        self.assertEqual(profiles[0]["name"], "FPS Low Deadzone")

    def test_pwa_assets_served(self) -> None:
        ctrl = self.client.get("/controller")
        self.assertEqual(ctrl.status_code, 200)
        self.assertIn('rel="manifest"', ctrl.text)

        manifest = self.client.get("/manifest.webmanifest")
        self.assertEqual(manifest.status_code, 200)
        self.assertEqual(manifest.json()["short_name"], "UniPlay")
        self.assertEqual(manifest.json()["orientation"], "landscape")

        sw = self.client.get("/sw.js")
        self.assertEqual(sw.status_code, 200)
        self.assertIn("uniplay-pwa-v1", sw.text)

        icon_192 = self.client.get("/static/icons/icon-192.png")
        icon_512 = self.client.get("/static/icons/icon-512.png")
        self.assertEqual(icon_192.status_code, 200)
        self.assertEqual(icon_512.status_code, 200)


if __name__ == "__main__":
    unittest.main()
