#!/data/data/com.termux/files/usr/bin/python3
import os, subprocess, json, hashlib, time, threading
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

IMEI1 = "861645072209091"
IMEI2 = "861645072209083"
SERIAL = "995HWGMN69CI8T6D"
MAC_DEV = "50:05:6e:ae:54:01"
MAC_RAND = "ea:12:5b:9c:fd:e3"

def get_battery():
    try:
        data = subprocess.getoutput("termux-battery-status 2>/dev/null")
        return json.loads(data)
    except:
        return {"percentage": "?", "status": "unknown", "temperature": "?"}

def generate_keys():
    combined = IMEI1 + MAC_DEV + SERIAL
    return {
        "sha256": hashlib.sha256(combined.encode()).hexdigest(),
        "md5": hashlib.md5(combined.encode()).hexdigest(),
        "short_hash": hashlib.sha256(combined.encode()).hexdigest()[:16],
        "imei_hash": hashlib.sha256(IMEI1.encode()).hexdigest()[:16],
        "debug_key": "ColorOS_Debug_2026",
        "mtk_default": "MTK_Unlock_Token"
    }

HTML = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🔓 Jailbreak Dashboard • Reno 13 Pro 5G</title>
    <style>
        body { font-family: -apple-system, sans-serif; background: #0b0c0e; color: #e5e7eb; padding: 20px; margin: 0; }
        .container { max-width: 750px; margin: auto; }
        h1 { font-size: 28px; letter-spacing: 1px; }
        .card { background: #1c1e22; border-radius: 16px; padding: 18px; margin: 16px 0; border-left: 4px solid #007aff; }
        .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .label { color: #9ca3af; font-size: 14px; }
        .value { font-size: 18px; font-weight: 500; }
        .hash-box { font-family: monospace; background: #0b0c0e; padding: 6px; border-radius: 6px; border: 1px solid #2a2d30; word-break: break-all; font-size: 14px; }
        button { background: #2a2d30; color: white; border: none; padding: 14px; border-radius: 12px; font-size: 16px; font-weight: 500; width: 100%; cursor: pointer; transition: 0.2s; margin: 4px 0; }
        button.primary { background: #007aff; }
        button.danger { background: #ff3b30; }
        button.warning { background: #f0ad4e; color: #000; }
        button:hover { filter: brightness(1.2); }
        .log { background: #141618; border-radius: 12px; padding: 14px; font-family: monospace; font-size: 13px; white-space: pre-wrap; max-height: 400px; overflow-y: auto; border: 1px solid #2a2d30; margin: 16px 0; }
        .warning { background: #1c1e22; border-left: 4px solid #ffcc00; padding: 12px; border-radius: 8px; margin: 16px 0; color: #ffcc00; }
        .footer { text-align: center; color: #6b7280; font-size: 13px; margin-top: 30px; }
        .status-dot { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; }
        .dot-green { background: #34c759; }
        .dot-red { background: #ff3b30; }
        .dot-yellow { background: #f0ad4e; }
    </style>
</head>
<body>
<div class="container">
    <h1>🔓 Jailbreak Dashboard</h1>
    <div class="warning">⚠️ On‑device mtkclient will fail – true unlock requires a separate host (PC or second Android with USB‑OTG).</div>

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
        <div class="label">⚡ Battery</div>
        <div class="grid2">
            <div><span class="label">Charge</span><br><span class="value" id="batt">...</span></div>
            <div><span class="label">Status</span><br><span class="value" id="batt_status">...</span></div>
            <div><span class="label">Temperature</span><br><span class="value" id="batt_temp">...</span></div>
        </div>
    </div>

    <div class="card">
        <div class="label">🔑 Generated Keys</div>
        <div class="grid2" id="keyGrid">
            <div><span class="label">SHA‑256</span><br><span class="hash-box" id="k1">...</span></div>
            <div><span class="label">MD5</span><br><span class="hash-box" id="k2">...</span></div>
            <div><span class="label">Short Hash</span><br><span class="hash-box" id="k3">...</span></div>
            <div><span class="label">IMEI Hash</span><br><span class="hash-box" id="k4">...</span></div>
            <div><span class="label">Debug Key</span><br><span class="hash-box" id="k5">...</span></div>
            <div><span class="label">MTK Default</span><br><span class="hash-box" id="k6">...</span></div>
        </div>
        <button class="warning" onclick="fetch('/api?action=refresh_keys').then(()=>updateInfo())">🔄 Refresh Keys</button>
    </div>

    <div style="display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0;">
        <button class="primary" onclick="runAction('jailbreak')">🔓 Jailbreak Now (All)</button>
        <button onclick="runAction('sync')">🔄 Sync Trees</button>
        <button onclick="runAction('battery')">🔋 Battery Fix</button>
        <button onclick="runAction('status')">📡 Refresh Status</button>
    </div>

    <div class="log" id="logOutput">Ready.</div>

    <div class="footer">Oppo Reno 13 Pro 5G • ColorOS 16 • PHB Rootless</div>
</div>

<script>
    async function runAction(action) {
        const log = document.getElementById('logOutput');
        log.textContent = '⏳ Running ' + action + '...\n';
        try {
            const resp = await fetch('/api?action=' + action);
            const reader = resp.body.getReader();
            const decoder = new TextDecoder();
            let result = '';
            while (true) {
                const { value, done } = await reader.read();
                if (done) break;
                result += decoder.decode(value);
                log.textContent = result;
                log.scrollTop = log.scrollHeight;
            }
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
            document.getElementById('batt').textContent = data.battery.percentage + '%';
            document.getElementById('batt_status').textContent = data.battery.status;
            document.getElementById('batt_temp').textContent = data.battery.temperature + '°C';
            const keys = data.keys;
            document.getElementById('k1').textContent = keys.sha256;
            document.getElementById('k2').textContent = keys.md5;
            document.getElementById('k3').textContent = keys.short_hash;
            document.getElementById('k4').textContent = keys.imei_hash;
            document.getElementById('k5').textContent = keys.debug_key;
            document.getElementById('k6').textContent = keys.mtk_default;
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
            batt = get_battery()
            info = {
                "imei1": IMEI1,
                "imei2": IMEI2,
                "serial": SERIAL,
                "mac": MAC_DEV,
                "battery": batt,
                "keys": generate_keys()
            }
            self.wfile.write(json.dumps(info).encode())
        elif parsed.path.startswith('/api'):
            query = parse_qs(parsed.query)
            action = query.get('action', [''])[0]
            self.send_response(200)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            def stream_output(cmd):
                proc = subprocess.Popen(cmd, shell=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
                for line in proc.stdout:
                    self.wfile.write(line.encode())
                    self.wfile.flush()
                proc.wait()
            if action == 'sync':
                stream_output("bash ~/phb_full_fix_sync.sh 2>&1")
            elif action == 'battery':
                stream_output("source ~/.bashrc 2>/dev/null; phb-battery 2>/dev/null || echo 'phb-battery not active'")
            elif action == 'refresh_keys':
                self.wfile.write(json.dumps(generate_keys(), indent=2).encode())
            elif action == 'jailbreak':
                stream_output("bash ~/jailbreak_honest.sh 2>&1")
            else:
                self.wfile.write(b"Unknown action")
        else:
            self.send_response(404)
            self.end_headers()

def run():
    server = HTTPServer(('0.0.0.0', 8080), Handler)
    print("🌐 Jailbreak Dashboard running at http://localhost:8080")
    print("📱 Open in Termux: termux-open http://127.0.0.1:8080")
    server.serve_forever()

if __name__ == '__main__':
    run()
