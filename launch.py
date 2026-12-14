#!/usr/bin/env python3
"""Cross-platform launcher for the PHB Global Command Center.

Works on Termux, Linux, macOS, and Windows without a POSIX shell:

    python launch.py
    python launch.py --host 0.0.0.0 --port 8080
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
API_DIR = ROOT / "phb-api"


def build_command(host: str, port: int, reload: bool = False) -> list[str]:
    command = [
        sys.executable,
        "-m",
        "uvicorn",
        "main:app",
        "--host",
        host,
        "--port",
        str(port),
        "--log-level",
        "info",
        "--access-log",
    ]
    if reload:
        command.append("--reload")
    return command


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default=os.environ.get("PHB_HOST", "127.0.0.1"))
    parser.add_argument("--port", type=int, default=os.environ.get("PHB_PORT", "8000"))
    parser.add_argument("--reload", action="store_true", help="reload on source changes")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    env = dict(os.environ)
    existing = env.get("PYTHONPATH", "")
    env["PYTHONPATH"] = str(ROOT) + (os.pathsep + existing if existing else "")
    env.setdefault("PYTHONUTF8", "1")

    print(f"PHB Command Center listening on http://{args.host}:{args.port}", flush=True)
    return subprocess.call(build_command(args.host, args.port, args.reload), cwd=API_DIR, env=env)


if __name__ == "__main__":
    raise SystemExit(main())
