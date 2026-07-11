#!/data/data/com.termux/files/usr/bin/python3
import os, subprocess, json, time, socket, re
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

# Collect device info from system
def get_device_info():
    info = {}
    # Battery
    batt = subprocess.getoutput("termux-battery-status 2>/dev/null")
    try:
        batt_json = json.loads(batt)
        info['percentage'] = batt_json.get('percentage', '?')
        info['status'] = batt_json.get('status', '?')
        info['temperature'] = batt_json.get('temperature', '?')
    except:
        info['percentage'] = '?'
        info['status'] = 'unknown'
    # IMEI (from image: 861645072209091, 861645072209083)
    imei1 = "861645072209091"
    imei2 = "861645072209083"
    # MAC addresses (from image: device MAC 50:05:6e:ae:54:01, random MAC ea:12:5b:9c:fd:e3)
    mac_device = "50:05:6e:ae:54:01"
    mac_random = "ea:12:5b:9c:fd:e3"
    # IP
    ip = subprocess.getoutput("ip -4 addr show wlan0 | grep inet | awk '{print $2}' | cut -d/ -f1")
    if not ip.strip(): ip = "192.168.1.2"  # from image
    # Serial
    serial = "995HWGMN69CI8T6D"
    info['imei1'] = imei1
    info['imei2'] = imei2
    info['mac_device'] = mac_device
    info['mac_random'] = mac_random
    info['ip'] = ip.strip()
    info['serial'] = serial
    return info

HTML = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>🜂 PHB Jailbreak Profile – Oppo Reno 13 Pro 5G</title>
    <style>
        body { font-family: -apple-system, sans-serif; background: #0b0c0e; color: #e5e7eb; padding: 20px; margin: 0; }
        .container { max-width: 700px; margin: auto; }
        h1 { font-size: 26px; letter-spacing: 1px; }
        .card { background: #1c1e22; border-radius: 16px; padding: 18px; margin: 18px 0; border-left: 4px solid #007aff; }
        .card .label { color: #9ca3af; font-size: 14px; }
        .card .value { font-size: 18px; font-weight: 500; margin-top: 4px; }
        .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        button { background: #2a2d30; color: white; border: none; padding: 14px; border-radius: 12px; font-size: 16px; font-weight: 500; cursor: pointer; width: 100%; transition: 0.2s; }
        button.primary { background: #007aff; }
        button.danger { background: #ff3b30; }
        button:hover { filter: brightness(1.2); }
        .log { background: #141618; border-radius: 12px; padding: 14px; font-family: monospace; font-size: 13px; white-space: pre-wrap; max-height: 250px; overflow-y: auto; border: 1px solid #2a2d30; margin: 18px 0; }
        .warning { background: #1c1e22; border-left: 4px solid #ffcc00; padding: 12px; border-radius: 8px; margin: 18px 0; color: #ffcc00; }
        .footer { text-align: center; color: #6b7280; font-size: 13px; margin-top: 30px; }
    </style>
</head>
<body>
<div class="container">
    <h1>🜂 PHB Jailbreak Profile</h1>
    <div class="warning">⚠️ mtkclient must run on a separate host (PC or second Android). On‑device attempts will fail.</div>

    <div class="card">
        <div class="label">📱 Device Identity</div>
        <div class="grid2">
            <div><span class="label">IMEI 1</span><br><span class="value" id="imei1">...</span></div>
            <div><span class="label">IMEI 2</span><br><span class="value" id="imei2">...</span></div>
            <div><span class="label">Serial</span><br><span class="value" id="serial">...</span></div>
            <div><span class="label">Device MAC</span><br><span class="value" id="mac_dev">...</span></div>
        </div>
    </div>

    <div class="card">
        <div class="label">⚡ Battery & Network</div>
        <div class="grid2">
            <div><span class="label">Charge</span><br><span class="value" id="batt">...</span></div>
            <div><span class="label">Status</span><br><span class="value" id="batt_status">...</span></div>
            <div><span class="label">IP Address</span><br><span class="value" id="ip">...</span></div>
            <div><span class="label">Random MAC</span><br><span class="value" id="mac_rand">...</span></div>
        </div>
    </div>

    <div style="display: flex; gap: 12px; margin: 18px 0;">
        <button class="primary" onclick="runAction('mtk')">🔓 MTK Payload (var1=1)</button>
        <button onclick="runAction('mtk0')">🔓 var1=0</button>
        <button onclick="runAction('mtk2')">🔓 var1=2</button>
        <button onclick="runAction('mtkcrash')">💥 Crash</button>
    </div>

    <div style="display: flex; gap: 12px;">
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
            document.getElementById('mac_dev').textContent = data.mac_device;
            document.getElementById('mac_rand').textContent = data.mac_random;
            document.getElementById('ip').textContent = data.ip;
            document.getElementById('batt').textContent = data.percentage + '%';
            document.getElementById('batt_status').textContent = data.status;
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
            info = get_device_info()
            self.wfile.write(json.dumps(info).encode())
        elif parsed.path.startswith('/api'):
            query = parse_qs(parsed.query)
            action = query.get('action', [''])[0]
            output = ""
            if action == 'mtk':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 1 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtk0':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 0 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtk2':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --var1 2 2>&1 || echo 'mtkclient not found'")
            elif action == 'mtkcrash':
                output = subprocess.getoutput("cd ~/mtkclient && python3 mtk.py payload --skipwdt 1 --crash 2>&1 || echo 'mtkclient not found'")
            elif action == 'battery':
                output = subprocess.getoutput("source ~/.bashrc 2>/dev/null; phb-battery 2>/dev/null || echo 'phb-battery not active'")
            else:
                output = "Unknown action: " + action
            self.send_response(200)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            self.wfile.write(output.encode())
        else:
            self.send_response(404)
            self.end_headers()

def run():
    server = HTTPServer(('127.0.0.1', 8080), Handler)
    print("🌐 Jailbreak Profile running at http://127.0.0.1:8080")
    server.serve_forever()

if __name__ == '__main__':
    run()
