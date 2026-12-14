"""PHB Global Command Center API.

Serves the aggregated mesh state, engine logs and a live WebSocket feed. Iron
Dome protection is applied as middleware when the security package is importable,
so the API is protected even when the mesh is exposed through a public tunnel.
"""

from __future__ import annotations

import base64
import json
import os
import secrets
import sys
import time
from pathlib import Path

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import FileResponse, JSONResponse

HOME = os.path.expanduser(os.environ.get("PHB_HOME", "~/.phb"))


def _bootstrap_paths() -> None:
    candidates = [
        str(Path(__file__).resolve().parent),
        os.environ.get("PHB_VORTEX_PATH"),
        os.path.join(HOME, "vortex"),
        os.path.expanduser("~/phb-godcode-vortex"),
        os.path.expanduser("~/phb_live/phb-godcode-vortex"),
        os.path.join(HOME, "sec"),
        os.path.expanduser("~/phb-gcs-rootless_phone_system_0dayvoid"),
        os.path.expanduser("~/phb_live/phb-gcs-rootless_phone_system_0dayvoid"),
    ]
    for path in candidates:
        if path and os.path.isdir(path) and path not in sys.path:
            sys.path.insert(0, path)


_bootstrap_paths()

try:
    import phb_symbolic  # type: ignore
except Exception:
    phb_symbolic = None

STATE_PATH = os.environ.get("PHB_STATE", os.path.join(HOME, "state", "network_state.json"))
ENGINE_LOG = os.environ.get("PHB_ENGINE_LOG", os.path.join(HOME, "logs", "engine.log"))
MESH_URL = os.environ.get("PHB_MESH_URL", "http://127.0.0.1:7070")
STATIC = Path(__file__).resolve().parent / "static" / "index.html"

app = FastAPI(title="PHB Global Command Center", version="1.0")

IRON_DOME = False
try:
    from phbsec.irondome import IronDomeMiddleware  # type: ignore

    app.add_middleware(IronDomeMiddleware)
    IRON_DOME = True
except Exception:
    pass


AUTH_TOKEN = os.environ.get("PHB_API_TOKEN", "")
AUTH_USER = os.environ.get("PHB_API_USER", "")
AUTH_PASS = os.environ.get("PHB_API_PASS", "")
AUTH_ENABLED = bool(AUTH_TOKEN or (AUTH_USER and AUTH_PASS))
PUBLIC_PATHS = {"/health", "/manifest.webmanifest", "/sw.js", "/icon.svg"}


def authorized(headers, path: str, query_token: str = "") -> bool:
    if not AUTH_ENABLED or path in PUBLIC_PATHS:
        return True
    header = headers.get("authorization", "") or ""
    if AUTH_TOKEN and header.startswith("Bearer "):
        if secrets.compare_digest(header[7:], AUTH_TOKEN):
            return True
    if AUTH_TOKEN and query_token:
        if secrets.compare_digest(query_token, AUTH_TOKEN):
            return True
    if AUTH_USER and AUTH_PASS and header.startswith("Basic "):
        try:
            user, _, pw = base64.b64decode(header[6:]).decode().partition(":")
        except Exception:
            return False
        if secrets.compare_digest(user, AUTH_USER) and secrets.compare_digest(pw, AUTH_PASS):
            return True
    return False


@app.middleware("http")
async def _require_auth(request, call_next):
    if not authorized(request.headers, request.url.path, request.query_params.get("token", "")):
        return JSONResponse(
            {"error": "unauthorized"},
            status_code=401,
            headers={"WWW-Authenticate": 'Basic realm="PHB"'},
        )
    return await call_next(request)


def _empty_state() -> dict:
    return {
        "node": None,
        "updated": 0,
        "global": {"nodes": 0, "coherence": 0.0, "energy": 0.0,
                   "temporal_resonance": 0.0, "voxel_integrity": 0.0},
        "nodes": {},
        "pages": [],
    }


def read_state() -> dict:
    try:
        with open(STATE_PATH, "r", encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return _empty_state()


def _iron_dome_info() -> dict:
    try:
        from phbsec.irondome import blocked_ips  # type: ignore

        ips = blocked_ips()
        return {"enabled": True, "count": len(ips), "blocked": ips[-50:]}
    except Exception:
        return {"enabled": IRON_DOME, "count": 0, "blocked": []}


def _tail(path: str, lines: int = 200) -> list[str]:
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read().splitlines()[-lines:]
    except Exception:
        return []


def global_state() -> dict:
    state = read_state()
    state["mesh_url"] = MESH_URL
    state["iron_dome"] = _iron_dome_info()
    state["server_time"] = time.time()
    return state


@app.get("/")
def index():
    if STATIC.exists():
        return FileResponse(STATIC)
    return JSONResponse({"status": "PHB API online", "dashboard": "missing index.html"})


@app.get("/manifest.webmanifest")
def manifest():
    return FileResponse(STATIC.parent / "manifest.webmanifest", media_type="application/manifest+json")


@app.get("/sw.js")
def service_worker():
    return FileResponse(STATIC.parent / "sw.js", media_type="application/javascript")


@app.get("/icon.svg")
def icon():
    return FileResponse(STATIC.parent / "icon.svg", media_type="image/svg+xml")


@app.get("/health")
def health():
    return {"status": "online", "iron_dome": IRON_DOME, "state_path": STATE_PATH}


@app.get("/api/global_state")
def api_global_state():
    return global_state()


@app.get("/api/nodes")
def api_nodes():
    return read_state().get("nodes", {})


@app.get("/api/pages")
def api_pages(limit: int = 20):
    return read_state().get("pages", [])[: max(1, min(limit, 100))]


@app.get("/api/engine/logs")
def api_logs(lines: int = 200):
    return {"lines": _tail(ENGINE_LOG, max(1, min(lines, 1000)))}


@app.get("/api/insight")
def api_insight():
    pages = read_state().get("pages", [])
    return {"insight": pages[0].get("insight") if pages else None}


def _symbolic_context() -> dict:
    tunnel = ""
    try:
        tunnel = (Path(HOME) / "state" / "tunnel_url.txt").read_text(encoding="utf-8").strip()
    except OSError:
        pass
    return {
        "repo": "phb-ai-os",
        "tunnel_url": tunnel,
        "mesh_url": MESH_URL,
        "healthy": True,
    }


@app.get("/api/symbolic")
@app.get("/symbolic")
def api_symbolic():
    if phb_symbolic is None:
        return JSONResponse({"ok": False, "error": "phb_symbolic_unavailable"}, status_code=503)
    return phb_symbolic.describe()


@app.get("/api/symbolic/vortex")
@app.get("/symbolic/vortex")
def api_symbolic_vortex(seed: str = "api"):
    if phb_symbolic is None:
        return JSONResponse({"ok": False, "error": "phb_symbolic_unavailable"}, status_code=503)
    return phb_symbolic.execute("VORTEX", {"seed": seed})


@app.post("/api/symbolic/{command}")
@app.post("/symbolic/{command}")
async def api_symbolic_command(command: str, payload: dict | None = None):
    if phb_symbolic is None:
        return JSONResponse({"ok": False, "error": "phb_symbolic_unavailable"}, status_code=503)
    context = _symbolic_context()
    if payload:
        context.update(payload)
    return phb_symbolic.execute(command, context)


@app.post("/message")
async def message(payload: dict):
    """Backward-compatible cognition endpoint."""
    text = (payload or {}).get("message", "")
    pages = read_state().get("pages", [])
    insight = pages[0].get("insight") if pages else "The field is quiet."
    return {"input": text, "cognition": {"reply": insight}, "state": read_state().get("global", {})}


@app.websocket("/ws")
async def ws_feed(ws: WebSocket):
    if not authorized(ws.headers, "/ws", ws.query_params.get("token", "")):
        await ws.close(code=4401)
        return
    await ws.accept()
    try:
        while True:
            await ws.send_json(global_state())
            await __import__("asyncio").sleep(5)
    except WebSocketDisconnect:
        return
    except Exception:
        return
