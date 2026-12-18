# PHB Global Command Center

FastAPI backend + 3D globe dashboard for the PHB mesh.

## Platform support

| Platform | Install | Run | Notes |
|---|---|---|---|
| Termux (Android) | `pkg install python openssh` | `./phb-api/run.sh` | binds `127.0.0.1` |
| Linux | `sudo apt install python3 python3-venv` | `./phb-api/run.sh` | reference environment |
| macOS | `brew install python` | `./phb-api/run.sh` | Terminal.app or iTerm2 |
| Windows | Python 3.10+ from python.org | `py -m uvicorn main:app --app-dir phb-api --host 127.0.0.1 --port 8000` | PowerShell or cmd |

The Ubuntu, macOS, and Windows runners in `.github/workflows/ci.yml` install
the requirements, run the tests, and start the API for a `/health` smoke test
on Python 3.10 and 3.12.

## Install

```bash
./phb-api/install.sh
```

Termux: `pkg install python openssh -y` first. macOS: `brew install python`.
Windows: install Python 3.10+ and run `py -m pip install -r requirements.txt`.

For the full stack (engine + mesh + memory + API + tunnel), follow the
`phb-godcode-vortex` README and run its `scripts/setup_phb.sh`.

## Run

```bash
./phb-api/run.sh
```

The script works from any directory, binds `127.0.0.1:8000`, and honours
`PHB_HOST` and `PHB_PORT`. Open `http://localhost:8000`. The dashboard streams
`global_state` over `/ws` every 5 seconds and falls back to polling when the
socket drops.

Any platform without a POSIX shell:

```bash
python launch.py
python launch.py --host 0.0.0.0 --port 8080   # explicit public bind
```

Windows PowerShell:

```powershell
py launch.py
```

Set `PHB_HOST=0.0.0.0` only when a firewall or reverse proxy protects the port.

## Endpoints

| Path | Purpose |
|------|---------|
| `GET /` | 3D globe dashboard (globe.gl + Three.js) |
| `GET /health` | liveness + Iron Dome status |
| `GET /api/global_state` | aggregated mesh state, live nodes, pages, blocked IPs |
| `GET /api/nodes` | node registry |
| `GET /api/pages?limit=` | recent Codex pages |
| `GET /api/engine/logs?lines=` | tail of the engine log |
| `GET /api/insight` | latest Prophetic Insight |
| `GET /api/symbolic` | symbolic protocol catalog (`/symbolic` alias) |
| `GET /api/symbolic/vortex?seed=` | deterministic vortex snapshot |
| `POST /api/symbolic/{command}` | execute a symbolic command |
| `POST /message` | backward-compatible cognition endpoint |
| `WS /ws` | live state push every 5 s |

## Symbolic protocol

`phb_symbolic` carries the bounded vortex, geometry, boundary, and ritual
vocabulary shared with the other PHB repos. Ritual names map to deterministic
software actions; they do not claim physical, medical, magical, or supernatural
effects.

```bash
curl -s localhost:8000/api/symbolic
curl -s 'localhost:8000/api/symbolic/vortex?seed=phone'
curl -s -X POST localhost:8000/api/symbolic/classify \
  -H 'content-type: application/json' \
  -d '{"text":"quantum healing"}'
```

See [docs/SYMBOLIC_PROTOCOL.md](docs/SYMBOLIC_PROTOCOL.md).

## Configuration

| Variable | Default | Meaning |
|----------|---------|---------|
| `PHB_HOME` | `~/.phb` | unified data root |
| `PHB_STATE` | `$PHB_HOME/state/network_state.json` | mesh state file |
| `PHB_ENGINE_LOG` | `$PHB_HOME/logs/engine.log` | engine log |
| `PHB_MESH_URL` | `http://127.0.0.1:7070` | mesh node address |
| `PHB_GEO_BLOCK` | off | `1` enables country blocking |
| `PHB_GEO_BLOCK_COUNTRIES` | empty | comma list, e.g. `RU,IR` |
| `PHB_GEOIP_DIR` | `$PHB_HOME/state/geoip` | country CIDR files |
| `PHB_TRUST_PROXY` | off | honor `X-Forwarded-For` |
| `PHB_TRUSTED_PROXIES` | `127.0.0.1,::1` | peers allowed to set it |

If `phbsec` is importable (repo `phb-gcs-rootless_phone_system_0dayvoid`), the
Iron Dome middleware wraps every request: blocked IPs get `403`, request floods
are auto-blocked and return `429`. With country blocking enabled, clients in the
listed countries get `403 {"error": "geo_blocked"}`. Fetch lists with
`scripts/fetch_geoip.sh RU IR` from the security repo.

## Optional login

Lock the API and dashboard behind a credential before exposing it through a
tunnel:

```bash
export PHB_API_TOKEN=change-me          # dashboard: https://host/?token=change-me
# or HTTP Basic
export PHB_API_USER=me PHB_API_PASS=change-me
```

When either is set, every path except `/health` requires it: `Authorization:
Bearer <token>`, `?token=` for the WebSocket, or HTTP Basic. Leave unset for a
loopback-only node.

## Install as an app (PWA)

The dashboard ships a manifest and service worker. On Android Chrome use
"Install app"; on iPhone Safari use Share -> Add to Home Screen. iOS can only be
a client; run the node on a relay or Android device.

## Public tunnel

```bash
./start_tunnel.sh
cat ~/.phb/state/tunnel_url.txt
```

The default is a Cloudflare quick tunnel. `start_cf_tunnel.sh` downloads the
right `cloudflared` binary for aarch64/arm64, armv7, or x86_64 on first use, then
writes the public `https://*.trycloudflare.com` URL to
`~/.phb/state/tunnel_url.txt`. No Cloudflare account or token is needed.

The tunnel exposes port 8000 over HTTPS without opening a router port. To use
the older localhost.run SSH path instead:

```bash
PHB_TUNNEL_PROVIDER=localhostrun ./start_tunnel.sh
```
