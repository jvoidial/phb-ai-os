#!/data/data/com.termux/files/usr/bin/bash

IP="192.168.0.1"
USER=$1
PASS=$2

OUT="phb_sync_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "======================================"
echo " PHB ROOTLESS SYNC (LTE STABILISER)"
echo "======================================"

echo "[1] LOGIN + TOKEN CAPTURE"
RESP=$(curl -s -c "$OUT/cookies.txt" \
-d "username=$USER&password=$PASS" \
"http://$IP/login.cgi")

echo "$RESP" > "$OUT/login.txt"

TOKEN=$(echo "$RESP" | grep -o '<token>[^<]*' | cut -d'>' -f2)
echo "TOKEN=$TOKEN"

if [ -n "$TOKEN" ]; then
  echo "token=$TOKEN" >> "$OUT/cookies.txt"
fi

echo
echo "[2] FORCE LTE RE-ATTACH (TOWER SYNC)"
curl -s -b "$OUT/cookies.txt" \
"http://$IP/xml_action.cgi?method=set&module=network&file=reset_lte" \
-o "$OUT/lte_reset.txt"

echo "LTE reset sent..."

echo
echo "[3] WAN RECONNECT"
curl -s -b "$OUT/cookies.txt" \
"http://$IP/xml_action.cgi?method=set&module=internet&file=wan_reconnect" \
-o "$OUT/wan.txt"

echo "WAN reconnect sent..."

echo
echo "[4] NETWORK STABILITY TEST"
ping -c 5 8.8.8.8 > "$OUT/ping.txt"

echo "PING RESULT:"
cat "$OUT/ping.txt"

echo
echo "[5] ROUTE CHECK"
curl -s https://api.ipify.org > "$OUT/ip.txt"
echo "PUBLIC IP:"
cat "$OUT/ip.txt"

echo
echo "[6] SUMMARY"
echo "Saved: $OUT"

