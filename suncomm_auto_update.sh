#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_auto_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM AUTO UPDATE ==="

echo "[1] Get token"

LOGIN=$(wget -qO- \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

echo "$LOGIN" | tee "$OUT/login.raw"

TOKEN=$(echo "$LOGIN" | grep -oP '(?<=<token>).*?(?=</token>)')

echo "TOKEN=$TOKEN"


echo
echo "[2] Check firmware"

wget --auth-no-challenge \
--user="$USER" \
--password="$PASS" \
-O "$OUT/check.raw" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" || true


echo
echo "[3] RAW UPDATE RESPONSE"

cat "$OUT/check.raw" 2>/dev/null


echo
echo "[4] Extract"

NEW=$(strings "$OUT/check.raw" | grep -i "newVersion" | head -1)
URL=$(strings "$OUT/check.raw" | grep -i "downloadAddr" | head -1)
HASH=$(strings "$OUT/check.raw" | grep -i "sha256" | head -1)


echo "$NEW"
echo "$URL"
echo "$HASH"


echo
echo "[5] Trigger update"

wget --auth-no-challenge \
--user="$USER" \
--password="$PASS" \
-O "$OUT/update.raw" \
"http://$IP/onlineUpdate" || true


echo
echo "DONE"
echo "$OUT"

