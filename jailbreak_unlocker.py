#!/data/data/com.termux/files/usr/bin/python3
import os, subprocess, json, hashlib, socket, re
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

# Device identity (from your screenshots)
IMEI1 = "861645072209091"
IMEI2 = "861645072209083"
SERIAL = "995HWGMN69CI8T6D"
MAC_DEV = "50:05:6e:ae:54:01"
MAC_RAND = "ea:12:5b:9c:fd:e3"
IP = "192.168.1.2"

def get_battery():
    try:
        data = subprocess.getoutput("termux-battery-status 2>/dev/null")
        return json.loads(data)
    except:
        return {"percentage": "?", "status": "unknown"}

def imei_hash(imei):
    return hashlib.sha256(imei.encode()).hexdigest()[:16]  # short token

HTML = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🔓 One‑Click Jailbreak • Reno 13 Pro 5G</title>
    <style>
        body { font-family: -apple-system, sans-serif; background: #0b0c0e; color: #e5e7eb; padding: 20px; margin: 0; }
        .container { max-width: 700px; margin: auto; }
        h1 { font-size: 28px; letter-spacing: 1px; }
        .card { background: #1c1e22; border-radius: 16px; padding: 18px; margin: 16px 0; border-left: 4px solid #007aff; }
        .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .label { color: #9ca3af; font-size: 14px; }
        .value { font-size: 18px; font-weight: 500; }
        button { background: #2a2d30; color: white; border: none; padding: 14px; border-radius: 12px; font-size: 16px; font-weight: 500; width: 100%; cursor: pointer; transition: 0.2s; }
        button.primary { background: #007aff; }
        button.danger { background: #ff3b30; }
        button.warning { background: #f0ad4e; color: #000; }
        button:hover { filter: brightness(1.2); }
        .log { background: #141618; border-radius: 12px; padding: 14px; font-family: monospace; font-size: 13px; white-space: pre-wrap; max-height: 300px; overflow-y: auto; border: 1px solid #2a2d30; margin: 16px 0; }
        .warning { background: #1c1e22; border-left: 4px solid #ffcc00; padding: 12px; border-radius: 8px; margin: 16px 0; color: #ffcc00; }
        .footer { text-align: center; color: #6b7280; font-size: 13px; margin-top: 30px; }
        .hash-box { font-family: monospace; background: #0b0c0e; padding: 8px; border-radius: 8px; border: 1px solid #2a2d30; }
    </style>
</head>
<body>
<div class="container">
    <h1>🔓 One‑Click Jailbreak</h1>
    <div class="warning">⚠️ Requires separate host (PC or second Android with USB‑OTG) for actual unlock. On‑device attempts will fail.</div>

    <div class="card">
        <div class="label">📱 Device Identity</div>
        <div class="grid2">
            <div><span class="label">IMEI 1</span><br><span class="value" id="imei1">...</span></div>
            <div><span class="label">IMEI 2</span><br><span class="value" id="imei2">...</span></div>
            <div><span class="label">Serial</span><br><span class="value" id="serial">...</span></div>
            <div><span class="label">Device MAC</span><br><span class="value" id="mac">...</span></div>
        </div>
    </div>

    <div class="card">
        <div class="label">⚡ IMEI Hash Decoder (SHA‑256 token)</div>
        <div class="grid2">
            <div><span class="label">Hash (IMEI1)</span><br><span class="value hash-box" id="hash1">...</span></div>
            <div><span class="label">Hash (IMEI2)</span><br><span class="value hash-box" id="hash2">...</span></div>
        </div>
        <button class="warning" onclick="runAction('hash')">🔄 Refresh Hashes</button>
    </div>

    <div style="display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0;">
        <button class="primary" onclick="runAction('mtk1')">🔓 var1=1</button>
        <button onclick="runAction('mtk0')">var1=0</button>
        <button onclick="runAction('mtk2')">var1=2</button>
        <button class="danger" onclick="runAction('mtkcrash')">💥 Crash</button>
        <button onclick="runAction('hashmtk')">🔑 Hash as var1</button>
    </div>

    <div style="display: flex; gap: 8px; flex-wrap: wrap;">
        <button onclick="runAction('battery')">🔋 Battery Fix</button>
        <button onclick="runAction('status')">📡 Refresh Status</button>
    </div>

    <div class="log" id="logOutput">Ready.</div>

    <div class="footer">Oppo Reno 13 Pro 5G • ColorOS 16 • PHB Rootless</div>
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
        updateInfo();
    }

    async function updateInfo() {
        try {
            const resp = await fetch('/info');
            const data = await resp.json();
            document.getElementById('imei1').textContent = data.imei1;
            document.getElementById('imei2').textContent = data.imei2;
            document.getElementById('serial').textContent = data.serial;
            document.getElementById('mac').textContent = data.mac;
            document.getElementById('hash1').textContent = data.hash1;
            document.getElementById('hash2').textContent = data.hash2;
        } catch(e) {}
    }

    updateInfo();
    setInterval(updateInfo, 5000);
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
            self.wfile.write(HTML.encode())
        elif parsed.path == '/info':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            info = {
                "imei1": IMEI1,
                "imei2": IMEI2,
                "serial": SERIAL,
                "mac": MAC_DEV,
                "hash1": imei_hash(IMEI1),
                "hash2": imei_hash(IMEI2)
            }
            self.wfile.write(json.dumps(info).encode())
        elif parsed.path.startswith('/api'):
            query = parse_qs(parsed.query)
            action = query.get('action', [''])[0]
            output = ""
            if action == 'mtk1':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 1 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtk0':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 0 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtk2':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 2 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtkcrash':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --crash 2>&1 || echo 'mtkclient not found'")
            elif action == 'hashmtk':
                h = imei_hash(IMEI1)
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{h}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'battery':
                output = subprocess.getoutput("source ~/.bashrc 2>/dev/null; phb-battery 2>/dev/null || echo 'phb-battery not active'")
            elif action == 'hash':
                output = f"Hash1: {imei_hash(IMEI1)}\nHash2: {imei_hash(IMEI2)}"
            else:
                output = "Unknown action"
            self.send_response(200)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            self.wfile.write(output.encode())
        else:
            self.send_response(404)
            self.end_headers()

def run():
    server = HTTPServer(('0.0.0.0', 8080), Handler)
    print("🌐 One‑Click Jailbreak page running at http://localhost:8080")
    print("📱 Open in Termux: termux-open http://127.0.0.1:8080")
    server.serve_forever()

if __name__ == '__main__':
    run()
