#!/data/data/com.termux/files/usr/bin/python3
import os
import subprocess
import json
import time
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

HTML_PAGE = '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🜂 PHB Jailbreak – Oppo Reno 13 Pro 5G</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, sans-serif; background: #0b0c0e; color: #e5e7eb; margin: 0; padding: 20px; }
        .container { max-width: 640px; margin: 0 auto; }
        header { text-align: center; padding: 30px 0; border-bottom: 1px solid #2a2d30; }
        h1 { font-size: 28px; letter-spacing: 1px; margin: 0; }
        .badge { display: inline-block; background: #1e8b4c; color: white; padding: 4px 14px; border-radius: 20px; font-size: 14px; margin-top: 8px; }
        .status { background: #1c1e22; border-radius: 12px; padding: 18px; margin: 20px 0; border-left: 4px solid #34c759; }
        .status .label { color: #9ca3af; font-size: 14px; }
        .status .value { font-size: 18px; font-weight: 600; margin-top: 4px; }
        .btn-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 20px 0; }
        button { background: #2a2d30; color: white; border: none; padding: 16px; border-radius: 12px; font-size: 16px; font-weight: 500; cursor: pointer; transition: 0.2s; }
        button:hover { background: #3a3d40; }
        button.primary { background: #007aff; color: white; }
        button.primary:hover { background: #0066cc; }
        button.danger { background: #ff3b30; }
        button.danger:hover { background: #cc2d24; }
        .log-area { background: #141618; border-radius: 12px; padding: 16px; font-family: monospace; font-size: 13px; white-space: pre-wrap; max-height: 300px; overflow-y: auto; border: 1px solid #2a2d30; margin: 20px 0; }
        .footer { text-align: center; font-size: 13px; color: #6b7280; margin-top: 30px; border-top: 1px solid #2a2d30; padding-top: 20px; }
        .warning { color: #ffcc00; font-size: 14px; background: #1c1e22; padding: 12px; border-radius: 8px; border-left: 4px solid #ffcc00; margin: 15px 0; }
    </style>
</head>
<body>
<div class="container">
    <header>
        <h1>🜂 PHB Jailbreak</h1>
        <div class="badge">Rootless • Reno 13 Pro 5G</div>
    </header>

    <div class="status">
        <div class="label">📊 System Status</div>
        <div id="statusText" class="value">Loading...</div>
    </div>

    <div class="btn-grid">
        <button class="primary" onclick="runAction('battery')">🔋 Battery Fix</button>
        <button class="primary" onclick="runAction('robox')">🤖 Roblox Inject</button>
        <button class="danger" onclick="runAction('mtk')">⚠️ MTK Payload</button>
        <button onclick="runAction('sync')">🔄 Sync Trees</button>
        <button onclick="runAction('paradox')">🌀 Paradox Engine</button>
        <button onclick="runAction('status')">📡 Refresh Status</button>
    </div>

    <div class="warning">
        ⚠️ BROM exploitation requires an external host (PC or second Android).<br>
        Buttons run local commands – results will reflect that.
    </div>

    <div class="log-area" id="logOutput">Ready.</div>

    <div class="footer">
        PHB Rootless Environment • Oppo Reno 13 Pro 5G (ColorOS 16)
    </div>
</div>

<script>
    async function runAction(action) {
        const log = document.getElementById('logOutput');
        log.textContent = '⏳ Running ' + action + '...';
        try {
            const resp = await fetch('/api?action=' + action);
            const data = await resp.text();
            log.textContent = data || '✅ Done (no output)';
        } catch (e) {
            log.textContent = '❌ Error: ' + e.message;
        }
        // Refresh status after action
        updateStatus();
    }

    async function updateStatus() {
        try {
            const resp = await fetch('/status');
            const data = await resp.json();
            const status = document.getElementById('statusText');
            status.innerHTML = `Battery: ${data.battery}% (${data.charging})<br>`;
            status.innerHTML += `Unified Tree: ${data.tree_ok ? '✅' : '❌'}<br>`;
            status.innerHTML += `Roblox Daemon: ${data.daemon_running ? '🟢 Running' : '🔴 Stopped'}`;
        } catch (e) {
            document.getElementById('statusText').textContent = 'Error loading status';
        }
    }

    updateStatus();
    setInterval(updateStatus, 5000);
</script>
</body>
</html>
'''

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path == '/':
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            self.wfile.write(HTML_PAGE.encode())
        elif parsed.path == '/status':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            # Collect status
            batt = subprocess.getoutput("termux-battery-status 2>/dev/null | jq -r '.percentage'")
            if not batt.strip(): batt = '?'
            charging = subprocess.getoutput("phb-battery 2>/dev/null | head -1")
            if not charging.strip(): charging = 'unknown'
            tree_ok = os.path.exists(os.path.expanduser("~/rootless_unified"))
            daemon = subprocess.getoutput("pgrep -f auto_inject_persistence.sh") != ""
            status = {
                "battery": batt,
                "charging": charging,
                "tree_ok": tree_ok,
                "daemon_running": daemon
            }
            self.wfile.write(json.dumps(status).encode())
        elif parsed.path.startswith('/api'):
            query = parse_qs(parsed.query)
            action = query.get('action', [''])[0]
            output = ""
            if action == 'battery':
                output = subprocess.getoutput("source ~/.bashrc 2>/dev/null; phb-battery 2>/dev/null || echo 'phb-battery not active'")
            elif action == 'robox':
                output = subprocess.getoutput("cd ~/rootless_unified && ./auto_inject_persistence.sh 2>&1 || echo 'script not found'")
            elif action == 'mtk':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 1 2>&1 || echo 'mtkclient not found or command failed'")
            elif action == 'sync':
                output = subprocess.getoutput("~/phb_full_fix_sync.sh 2>&1 || echo 'sync script not found'")
            elif action == 'paradox':
                output = subprocess.getoutput("cd ~/rootless_unified && python3 paradox_engine.py --quick 2>&1 || echo 'paradox engine error'")
            elif action == 'status':
                output = "Status refreshed."
            else:
                output = "Unknown action: " + action
            self.send_response(200)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            self.wfile.write(output.encode())
        else:
            self.send_response(404)
            self.end_headers()

def run_server():
    server = HTTPServer(('127.0.0.1', 8080), Handler)
    print("🌐 PHB Jailbreak Server running at http://127.0.0.1:8080")
    print("📱 Open in Termux: termux-open http://127.0.0.1:8080")
    server.serve_forever()

if __name__ == '__main__':
    run_server()
