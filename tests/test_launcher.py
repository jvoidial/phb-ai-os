import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

import launch  # noqa: E402


class LauncherTests(unittest.TestCase):
    def test_default_binds_loopback(self):
        command = launch.build_command("127.0.0.1", 8000)
        self.assertEqual(command[command.index("--host") + 1], "127.0.0.1")
        self.assertEqual(command[command.index("--port") + 1], "8000")

    def test_reload_flag(self):
        self.assertIn("--reload", launch.build_command("127.0.0.1", 8000, reload=True))


if __name__ == "__main__":
    unittest.main()
