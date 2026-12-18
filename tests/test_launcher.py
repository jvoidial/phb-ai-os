import os
import sys
import unittest
from pathlib import Path
from unittest import mock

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

    def test_explicit_port_overrides_invalid_env(self):
        with mock.patch.dict(os.environ, {"PHB_PORT": "invalid"}):
            args = launch.build_parser().parse_args(["--port", "8080"])
        self.assertEqual(args.port, 8080)

    def test_invalid_env_port_is_reported_when_selected(self):
        with mock.patch.dict(os.environ, {"PHB_PORT": "invalid"}):
            with self.assertRaises(SystemExit):
                launch.build_parser().parse_args([])


if __name__ == "__main__":
    unittest.main()
