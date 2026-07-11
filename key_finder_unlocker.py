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

def generate_keys():
    keys = {}
    # Hash combinations
    combined = IMEI1 + MAC_DEV + SERIAL
    keys['sha256'] = hashlib.sha256(combined.encode()).hexdigest()
    keys['md5'] = hashlib.md5(combined.encode()).hexdigest()
    keys['sha1'] = hashlib.sha1(combined.encode()).hexdigest()
    # Short variants
    keys['short_hash'] = keys['sha256'][:16]
    keys['short_md5'] = keys['md5'][:16]
    # Debug common keys
    keys['debug_key'] = "ColorOS_Debug_2026"
    keys['mtk_default'] = "MTK_Unlock_Token"
    # IMEI based
    keys['imei_hash'] = hashlib.sha256(IMEI1.encode()).hexdigest()[:16]
    keys['imei_full'] = hashlib.sha256(IMEI1.encode()).hexdigest()
    return keys

HTML = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🔑 Key Finder + Jailbreak • Reno 13 Pro 5G</title>
    <style>
        body { font-family: -apple-system, sans-serif; background: #0b0c0e; color: #e5e7eb; padding: 20px; margin: 0; }
        .container { max-width: 720px; margin: auto; }
        h1 { font-size: 28px; letter-spacing: 1px; }
        h2 { font-size: 20px; margin: 18px 0 8px; }
        .card { background: #1c1e22; border-radius: 16px; padding: 18px; margin: 16px 0; border-left: 4px solid #007aff; }
        .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .grid3 { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 12px; }
        .label { color: #9ca3af; font-size: 14px; }
        .value { font-size: 18px; font-weight: 500; }
        .hash-box { font-family: monospace; background: #0b0c0e; padding: 8px; border-radius: 8px; border: 1px solid #2a2d30; overflow-wrap: break-word; }
        button { background: #2a2d30; color: white; border: none; padding: 14px; border-radius: 12px; font-size: 16px; font-weight: 500; width: 100%; cursor: pointer; transition: 0.2s; }
        button.primary { background: #007aff; }
        button.danger { background: #ff3b30; }
        button.warning { background: #f0ad4e; color: #000; }
        button:hover { filter: brightness(1.2); }
        .log { background: #141618; border-radius: 12px; padding: 14px; font-family: monospace; font-size: 13px; white-space: pre-wrap; max-height: 350px; overflow-y: auto; border: 1px solid #2a2d30; margin: 16px 0; }
        .warning { background: #1c1e22; border-left: 4px solid #ffcc00; padding: 12px; border-radius: 8px; margin: 16px 0; color: #ffcc00; }
        .footer { text-align: center; color: #6b7280; font-size: 13px; margin-top: 30px; }
        .key-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 10px 0; }
    </style>
</head>
<body>
<div class="container">
    <h1>🔑 Key Finder + Jailbreak</h1>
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
        <div class="label">🔑 Generated Keys (ColorOS Debug Style)</div>
        <div class="key-grid" id="keyList">
            <div><span class="label">SHA‑256</span><br><span class="hash-box" id="key1">...</span></div>
            <div><span class="label">MD5</span><br><span class="hash-box" id="key2">...</span></div>
            <div><span class="label">Short Hash</span><br><span class="hash-box" id="key3">...</span></div>
            <div><span class="label">IMEI Hash</span><br><span class="hash-box" id="key4">...</span></div>
            <div><span class="label">Debug Key</span><br><span class="hash-box" id="key5">...</span></div>
            <div><span class="label">MTK Default</span><br><span class="hash-box" id="key6">...</span></div>
        </div>
        <button class="warning" onclick="runAction('refresh_keys')">🔄 Refresh Keys</button>
    </div>

    <div style="display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0;">
        <button class="primary" onclick="runAction('key1')">🔓 Use SHA‑256</button>
        <button onclick="runAction('key2')">MD5</button>
        <button onclick="runAction('key3')">Short Hash</button>
        <button onclick="runAction('key4')">IMEI Hash</button>
        <button onclick="runAction('key5')">Debug Key</button>
        <button onclick="runAction('key6')">MTK Default</button>
        <button class="danger" onclick="runAction('all_keys')">💥 Try All</button>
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
            const keys = data.keys;
            document.getElementById('key1').textContent = keys.sha256;
            document.getElementById('key2').textContent = keys.md5;
            document.getElementById('key3').textContent = keys.short_hash;
            document.getElementById('key4').textContent = keys.imei_hash;
            document.getElementById('key5').textContent = keys.debug_key;
            document.getElementById('key6').textContent = keys.mtk_default;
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
            keys = generate_keys()
            info = {
                "imei1": IMEI1,
                "imei2": IMEI2,
                "serial": SERIAL,
                "mac": MAC_DEV,
                "keys": keys
            }
            self.wfile.write(json.dumps(info).encode())
        elif parsed.path.startswith('/api'):
            query = parse_qs(parsed.query)
            action = query.get('action', [''])[0]
            output = ""
            keys = generate_keys()
            if action == 'key1':
                key = keys['sha256']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'key2':
                key = keys['md5']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'key3':
                key = keys['short_hash']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'key4':
                key = keys['imei_hash']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'key5':
                key = keys['debug_key']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'key6':
                key = keys['mtk_default']
                output = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1 || echo 'mtkclient not found'")
            elif action == 'all_keys':
                output = "Trying all keys...\\n"
                for name, key in keys.items():
                    out = subprocess.getoutput(f"cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 '{key}' 2>&1")
                    output += f"\\n--- {name} ---\\n{out}\\n"
            elif action == 'refresh_keys':
                output = json.dumps(keys, indent=2)
            elif action == 'battery':
                output = subprocess.getoutput("source ~/.bashrc 2>/dev/null; phb-battery 2>/dev/null || echo 'phb-battery not active'")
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
    print("🔑 Key Finder & Jailbreak page running at http://localhost:8080")
    print("📱 Open in Termux: termux-open http://127.0.0.1:8080")
    server.serve_forever()

if __name__ == '__main__':
    run()
