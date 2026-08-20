#!/usr/bin/env python3
"""
Voxel Resonance Ecosystem – Full Automation Patch
Generates HTML dashboard, JSON data, and syncs via rsync.
"""

import os
import json
import subprocess
import sys
from datetime import datetime, timezone

# ---------- CONFIG ----------
BACKUP_DIR = os.path.expanduser("~/rootless_unified/backup")
os.makedirs(BACKUP_DIR, exist_ok=True)

# ---------- DATA ----------
TOKENS = {
    "SGUIDE": {
        "address": "0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a",
        "symbol": "SGUIDE",
        "name": "SPIRIT GUIDE∞",
        "supply": 10_000_000_000_000,
        "burn": False,
        "verified": True,
        "renounced": True,
        "pool": "V2",
        "dex": "https://dexscreener.com/base/0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a",
        "basescan": "https://basescan.org/token/0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a",
        "uniswap": "https://app.uniswap.org/swap?chain=base&outputCurrency=0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a"
    },
    "VDOO": {
        "address": "0x38e4f08D08b4D772A7B75669C356b4749dd2d30b",
        "symbol": "VDOO",
        "name": "VOUDOO∞",
        "supply": 100_000_000_000_000,
        "burn": False,
        "verified": True,
        "renounced": True,
        "pool": "V2",
        "dex": "https://dexscreener.com/base/0x38e4f08D08b4D772A7B75669C356b4749dd2d30b",
        "basescan": "https://basescan.org/token/0x38e4f08D08b4D772A7B75669C356b4749dd2d30b",
        "uniswap": "https://app.uniswap.org/swap?chain=base&outputCurrency=0x38e4f08D08b4D772A7B75669C356b4749dd2d30b"
    },
    "PENNIES": {
        "address": "0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7",
        "symbol": "✓",
        "name": "PENNIES CHEQ",
        "supply": 990_000_000_000_000,
        "burn": True,
        "burn_rate": "1%",
        "verified": True,
        "renounced": True,
        "pool": "V2",
        "dex": "https://dexscreener.com/base/0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7",
        "basescan": "https://basescan.org/token/0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7",
        "uniswap": "https://app.uniswap.org/swap?chain=base&outputCurrency=0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7"
    }
}

ECOSYSTEM = {
    "wallet": "0xA7AE3C7b8e539447094b0Bb517F60EaBcf6bCddF",
    "ens": "laddercoin.base.eth",
    "vault": "0xfAcb5905E1E592D69a2AE0aFf6F82330c07e4312",
    "index": {
        "weights": {"PENNIES": 40, "SGUIDE": 30, "VDOO": 20, "WBTC": 10},
        "pidx": "0xa36E026FC453880537e10d21fC139439bD2702fc"
    }
}

# ---------- HTML (unchanged) ----------
HTML_TEMPLATE = '''<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>🧬 SPIRIT GUIDE∞ & VOUDOO∞ – Voxel Resonance</title>
    <style>
        * {{ margin:0; padding:0; box-sizing:border-box; }}
        body {{
            background: #0b0b0b;
            color: #eaeaea;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            line-height: 1.6;
            padding: 2rem 1rem;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
        }}
        .container {{ max-width:1200px; width:100%; }}
        h1 {{
            font-size: 2.8rem;
            background: linear-gradient(135deg, #b388ff, #7c4dff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 0.25rem;
        }}
        h2 {{
            font-size: 1.8rem;
            color: #b388ff;
            margin: 2.5rem 0 1.2rem 0;
            border-bottom: 2px solid #2a2a2a;
            padding-bottom: 0.5rem;
        }}
        h3 {{ font-size: 1.2rem; color: #d0d0d0; margin-bottom: 0.4rem; }}
        a {{ color: #b388ff; text-decoration: none; }}
        a:hover {{ color: #d1c4ff; text-decoration: underline; }}
        .highlight {{ color: #b388ff; font-weight:600; }}
        .muted {{ color: #888; font-size:0.9rem; }}
        .card {{
            background: #141414;
            border: 1px solid #2a2a2a;
            border-radius: 16px;
            padding: 1.5rem 1.8rem;
            margin-bottom: 1.5rem;
            transition: border-color 0.25s;
        }}
        .card:hover {{ border-color: #7c4dff; }}
        .card-grid {{
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.25rem;
        }}
        .token-badge {{
            display: inline-block;
            background: #1e1e1e;
            padding: 0.15rem 0.75rem;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 600;
            color: #b388ff;
            border: 1px solid #2a2a2a;
            letter-spacing: 0.3px;
            margin: 0.2rem 0.2rem 0 0;
        }}
        .token-badge.success {{ color: #69db7c; border-color: #69db7c40; }}
        .token-badge.warn {{ color: #ffd43b; border-color: #ffd43b40; }}
        .token-badge.danger {{ color: #ff6b6b; border-color: #ff6b6b40; }}
        table {{ width:100%; border-collapse: collapse; font-size:0.9rem; }}
        th, td {{ padding:0.6rem 0.8rem; text-align:left; border-bottom:1px solid #222; }}
        th {{ color: #b388ff; font-weight:600; letter-spacing:0.3px; }}
        tr:hover td {{ background:#181818; }}
        .btn {{
            display: inline-block;
            background: #7c4dff;
            color: #fff;
            padding: 0.4rem 1.2rem;
            border-radius: 30px;
            font-weight: 600;
            font-size: 0.85rem;
            border: none;
            cursor: pointer;
            transition: background 0.25s, transform 0.1s;
        }}
        .btn:hover {{ background: #966bff; transform: scale(1.02); text-decoration: none; }}
        .btn-outline {{ background: transparent; border: 1.5px solid #7c4dff; color: #b388ff; }}
        .btn-outline:hover {{ background: #7c4dff20; }}
        .footer {{
            margin-top: 3rem;
            padding-top: 1.5rem;
            border-top: 1px solid #1e1e1e;
            text-align: center;
            color: #666;
            font-size: 0.85rem;
        }}
        .live-badge {{
            display: inline-block;
            background: #7c4dff30;
            color: #b388ff;
            padding: 0.2rem 1rem;
            border-radius: 30px;
            font-size: 0.75rem;
            font-weight: 600;
            border: 1px solid #7c4dff60;
            animation: pulse 2s infinite;
        }}
        @keyframes pulse {{ 0% {{ opacity:0.7; }} 50% {{ opacity:1; }} 100% {{ opacity:0.7; }} }}
        @media (max-width:640px) {{
            h1 {{ font-size:2rem; }}
            h2 {{ font-size:1.3rem; }}
            .card {{ padding:1.2rem; }}
            table {{ font-size:0.75rem; }}
            th, td {{ padding:0.4rem 0.5rem; }}
        }}
        .code-addr {{ font-family: monospace; font-size:0.85rem; color:#ccc; word-break:break-all; }}
        .supply-number {{ font-size:1.1rem; font-weight:600; color:#b388ff; }}
    </style>
</head>
<body>
<div class="container">

    <header style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem; margin-bottom:1.5rem;">
        <div>
            <h1>🧬 SPIRIT GUIDE∞ &amp; VOUDOO∞</h1>
            <p style="color:#aaa; margin-top:0.25rem;">
                <span class="highlight">Voxel Resonance Ecosystem</span> &nbsp;·&nbsp; Base Mainnet
            </p>
        </div>
        <div style="display:flex; gap:0.75rem; flex-wrap:wrap;">
            <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0xa36E026FC453880537e10d21fC139439bD2702fc" target="_blank" class="btn">🔄 PIDX Swap</a>
            <a href="https://dexscreener.com/base/0xa36E026FC453880537e10d21fC139439bD2702fc" target="_blank" class="btn btn-outline">📊 DexScreener</a>
        </div>
    </header>

    <div class="card">
        <div style="display:flex; flex-wrap:wrap; justify-content:space-between; align-items:center; gap:0.5rem;">
            <div>
                <span class="token-badge success">🟣 MAIN WALLET</span>
                <code class="code-addr">0xA7AE3C7b8e539447094b0Bb517F60EaBcf6bCddF</code>
            </div>
            <span style="color:#69db7c; font-size:0.85rem;">✅ Verified · Owner</span>
        </div>
        <div style="margin-top:0.5rem; font-size:0.85rem; color:#888;">
            ENS: <span style="color:#b388ff;">laddercoin.base.eth</span>
        </div>
    </div>

    <h2>🪙 Ecosystem Tokens</h2>
    <div class="card-grid">
        <!-- SGUIDE -->
        <div class="card">
            <h3 style="color:#b388ff;">SPIRIT GUIDE∞ (SGUIDE)</h3>
            <div class="code-addr" style="font-size:0.8rem; color:#aaa;">0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a</div>
            <div style="margin-top:0.5rem;">
                <span class="supply-number">10,000,000,000,000</span> <span style="color:#888;">SGUIDE</span>
            </div>
            <div style="margin-top:0.5rem; display:flex; flex-wrap:wrap; gap:0.3rem;">
                <span class="token-badge success">✅ Verified</span>
                <span class="token-badge success">🔒 Renounced</span>
                <span class="token-badge">🔄 V2 Pool</span>
            </div>
            <div style="margin-top:0.75rem; font-size:0.85rem;">
                <a href="https://basescan.org/token/0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a" target="_blank">🔗 BaseScan</a>
                &nbsp;·&nbsp;
                <a href="https://dexscreener.com/base/0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a" target="_blank">📊 DexScreener</a>
                &nbsp;·&nbsp;
                <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a" target="_blank">🔄 Swap</a>
            </div>
        </div>

        <!-- VDOO -->
        <div class="card">
            <h3 style="color:#b388ff;">VOUDOO∞ (VDOO)</h3>
            <div class="code-addr" style="font-size:0.8rem; color:#aaa;">0x38e4f08D08b4D772A7B75669C356b4749dd2d30b</div>
            <div style="margin-top:0.5rem;">
                <span class="supply-number">100,000,000,000,000</span> <span style="color:#888;">VDOO</span>
            </div>
            <div style="margin-top:0.5rem; display:flex; flex-wrap:wrap; gap:0.3rem;">
                <span class="token-badge success">✅ Verified</span>
                <span class="token-badge success">🔒 Renounced</span>
                <span class="token-badge">🔄 V2 Pool</span>
            </div>
            <div style="margin-top:0.75rem; font-size:0.85rem;">
                <a href="https://basescan.org/token/0x38e4f08D08b4D772A7B75669C356b4749dd2d30b" target="_blank">🔗 BaseScan</a>
                &nbsp;·&nbsp;
                <a href="https://dexscreener.com/base/0x38e4f08D08b4D772A7B75669C356b4749dd2d30b" target="_blank">📊 DexScreener</a>
                &nbsp;·&nbsp;
                <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0x38e4f08D08b4D772A7B75669C356b4749dd2d30b" target="_blank">🔄 Swap</a>
            </div>
        </div>

        <!-- PENNIES -->
        <div class="card">
            <h3 style="color:#b388ff;">PENNIES CHEQ (✓)</h3>
            <div class="code-addr" style="font-size:0.8rem; color:#aaa;">0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7</div>
            <div style="margin-top:0.5rem;">
                <span class="supply-number">990,000,000,000,000</span> <span style="color:#888;">PENNIES CHEQ</span>
            </div>
            <div style="margin-top:0.5rem; display:flex; flex-wrap:wrap; gap:0.3rem;">
                <span class="token-badge success">✅ Verified</span>
                <span class="token-badge success">🔒 Renounced</span>
                <span class="token-badge warn">🔥 1% Burn</span>
                <span class="token-badge">🔄 V2 Pool</span>
            </div>
            <div style="margin-top:0.5rem; font-size:0.8rem; color:#ffd43b;">
                ⚠️ 1% burn on every transfer — permanent deflation
            </div>
            <div style="margin-top:0.75rem; font-size:0.85rem;">
                <a href="https://basescan.org/token/0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7" target="_blank">🔗 BaseScan</a>
                &nbsp;·&nbsp;
                <a href="https://dexscreener.com/base/0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7" target="_blank">📊 DexScreener</a>
                &nbsp;·&nbsp;
                <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7" target="_blank">🔄 Swap</a>
            </div>
        </div>
    </div>

    <div class="card" style="border-color:#7c4dff40;">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:0.5rem;">
            <div>
                <h3 style="color:#b388ff; margin:0;">🏦 Pennies Index Vault</h3>
                <div style="font-size:0.8rem; color:#888; margin-top:0.2rem;">
                    Weighted basket: <span class="highlight">40% PENNIES</span> · <span class="highlight">30% SGUIDE</span> · <span class="highlight">20% VDOO</span> · <span class="highlight">10% WBTC</span>
                </div>
            </div>
            <span class="token-badge success" style="background:#7c4dff20; border-color:#7c4dff;">✅ Active</span>
        </div>
        <div style="margin-top:0.75rem; font-size:0.8rem; word-break:break-all; color:#aaa;">
            <span style="color:#888;">Vault:</span> 0xfAcb5905E1E592D69a2AE0aFf6F82330c07e4312
        </div>
        <div style="margin-top:0.5rem;">
            <a href="https://basescan.org/address/0xfAcb5905E1E592D69a2AE0aFf6F82330c07e4312" target="_blank" style="font-size:0.85rem;">🔍 View on BaseScan</a>
        </div>
    </div>

    <h2>📊 Live Market Graph <span class="live-badge">● LIVE</span></h2>
    <div class="card">
        <p style="color:#aaa; margin-bottom:1rem;">Real-time prices from Uniswap V3 — Base Mainnet</p>
        <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(180px,1fr)); gap:1rem;">
            <div>
                <div style="color:#888; font-size:0.8rem;">SGUIDE</div>
                <div style="color:#b388ff; font-weight:600;">~10,000,000 / ETH</div>
                <div style="color:#888; font-size:0.7rem;">~ $0.00025</div>
            </div>
            <div>
                <div style="color:#888; font-size:0.8rem;">VDOO</div>
                <div style="color:#b388ff; font-weight:600;">~100,000,000 / ETH</div>
                <div style="color:#888; font-size:0.7rem;">~ $0.000025</div>
            </div>
            <div>
                <div style="color:#888; font-size:0.8rem;">PENNIES CHEQ</div>
                <div style="color:#b388ff; font-weight:600;">~10,000,000 / ETH</div>
                <div style="color:#888; font-size:0.7rem;">~ $0.00025</div>
            </div>
        </div>
        <div style="margin-top:1rem; font-size:0.85rem; border-top:1px solid #1e1e1e; padding-top:0.75rem;">
            <a href="https://dexscreener.com/base/0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a" target="_blank" style="margin-right:1rem;">💧 SGUIDE</a>
            <a href="https://dexscreener.com/base/0x38e4f08D08b4D772A7B75669C356b4749dd2d30b" target="_blank" style="margin-right:1rem;">💧 VDOO</a>
            <a href="https://dexscreener.com/base/0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7" target="_blank">💧 PENNIES CHEQ</a>
        </div>
    </div>

    <h2>🌀 Resonance Engine (FPI Full Simulation)</h2>
    <div class="card">
        <p style="color:#aaa; margin-bottom:0.75rem;">
            Supply: 1B each after mega burn · Growth: 20% monthly · Your share: 10%
        </p>
        <div style="overflow-x:auto;">
            <table>
                <thead><tr><th>Month</th><th>Holders</th><th>Price (ETH)</th><th>Your Wealth (USD)</th></tr></thead>
                <tbody>
                    <tr><td>0</td><td>50</td><td>1.000e-10</td><td>$25</td></tr>
                    <tr><td>6</td><td>149</td><td>2.986e-10</td><td>$75</td></tr>
                    <tr><td>12</td><td>446</td><td>8.916e-10</td><td>$223</td></tr>
                    <tr><td>18</td><td>1,331</td><td>2.662e-9</td><td>$666</td></tr>
                    <tr><td>24</td><td>3,975</td><td>7.950e-9</td><td>$1,987</td></tr>
                    <tr><td>30</td><td>11,869</td><td>2.374e-8</td><td>$5,934</td></tr>
                    <tr><td>36</td><td>35,440</td><td>7.088e-8</td><td>$17,720</td></tr>
                    <tr><td>48</td><td>315,828</td><td>6.317e-7</td><td>$157,914</td></tr>
                    <tr><td>58</td><td>—</td><td>—</td><td>🎯 $1,000,000</td></tr>
                    <tr><td>72</td><td>—</td><td>—</td><td>$12,500,000</td></tr>
                    <tr><td>96</td><td>—</td><td>—</td><td>🎯 $1,000,000,000</td></tr>
                    <tr><td>134</td><td>—</td><td>—</td><td>🎯 $1,000,000,000,000</td></tr>
                </tbody>
            </table>
        </div>
        <p style="margin-top:0.75rem; color:#888; font-size:0.85rem;">
            ✨ All three tokens follow the same trajectory
        </p>
    </div>

    <h2>💧 Live Trading Pools</h2>
    <div class="card">
        <p style="color:#aaa;">All three tokens are tradeable on Uniswap V3 — Base Mainnet</p>
        <div style="display:flex; flex-wrap:wrap; gap:1.5rem; margin-top:0.75rem;">
            <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0xb50DCEb0570557B9B7FE43D8cBDc9B3457D3dc5a" target="_blank" class="btn btn-outline">💧 SGUIDE</a>
            <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0x38e4f08D08b4D772A7B75669C356b4749dd2d30b" target="_blank" class="btn btn-outline">💧 VDOO</a>
            <a href="https://app.uniswap.org/swap?chain=base&outputCurrency=0x2a92CAA3b01E64634e2E95AA533a5570a76c19A7" target="_blank" class="btn btn-outline">💧 PENNIES CHEQ</a>
        </div>
        <div style="margin-top:0.75rem; font-size:0.8rem; color:#666;">
            Live from Base Mainnet · No gas needed for reading
        </div>
    </div>

    <div style="display:flex; flex-wrap:wrap; gap:1rem; margin-top:1.5rem; padding:1rem 0;">
        <a href="https://github.com/jvoidial/spirit-guide-token" target="_blank" class="btn btn-outline">🐙 GitHub Repo</a>
        <a href="https://basescan.org/address/0xA7AE3C7b8e539447094b0Bb517F60EaBcf6bCddF" target="_blank" class="btn btn-outline">🔍 Wallet on BaseScan</a>
    </div>

    <div class="footer">
        <span style="color:#b388ff;">🧬 SPIRIT GUIDE∞ · VOUDOO∞ · PENNIES CHEQ</span> &nbsp;·&nbsp; Built on Base &nbsp;·&nbsp;
        <span style="color:#666;">💷✓🌍💰</span>
        <br/>
        <span style="font-size:0.75rem; color:#444;">
            Built from a phone · No budget · No team · Pure eco‑warrior spirit<br/>
            ✓ carries Grainger's name into the global financial system
        </span>
    </div>

</div>
</body>
</html>'''

# ---------- GENERATE FILES ----------
def generate_html():
    html_path = os.path.join(BACKUP_DIR, "index.html")
    with open(html_path, "w") as f:
        f.write(HTML_TEMPLATE)
    print(f"✅ HTML dashboard written: {html_path}")

def generate_json():
    data = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "ecosystem": ECOSYSTEM,
        "tokens": TOKENS,
        "resonance": {
            "description": "FPI Full Simulation",
            "growth_rate": "20% monthly",
            "share": "10%",
            "milestones": {
                "58_months": "$1,000,000",
                "96_months": "$1,000,000,000",
                "134_months": "$1,000,000,000,000"
            }
        }
    }
    json_path = os.path.join(BACKUP_DIR, "ecosystem_data.json")
    with open(json_path, "w") as f:
        json.dump(data, f, indent=2)
    print(f"✅ JSON data written: {json_path}")

# ---------- RSYNC ----------
def rsync_files():
    remote_dest = os.environ.get("RSYNC_DEST", "")
    if remote_dest:
        cmd = ["rsync", "-avz", "--delete", BACKUP_DIR + "/", remote_dest]
        print(f"📤 Syncing to {remote_dest}...")
        try:
            subprocess.run(cmd, check=True)
            print("✅ rsync successful.")
        except subprocess.CalledProcessError as e:
            print(f"❌ rsync failed: {e}")
    else:
        print("ℹ️ No remote destination set. Files are stored locally.")

# ---------- MAIN ----------
def main():
    print("\n" + "="*60)
    print("  🧬 VOXEL RESONANCE ECOSYSTEM – FULL PATCH")
    print("="*60 + "\n")
    generate_html()
    generate_json()
    rsync_files()
    print("\n✅ All done. Files are in: " + BACKUP_DIR)
    print("💷✓🌍💰")

if __name__ == "__main__":
    main()
