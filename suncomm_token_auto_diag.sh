#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN=$1

OUT="suncomm_token_diag_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== TOKEN DIAGNOSTIC ==="
echo "TOKEN=$TOKEN"

ENDPOINTS="
sysinfo
internetconn
wan
esim_status
getMobileCfg
datausagestatus
checkNewVersion
otaUpdate
recovery_system
"

for E in $ENDPOINTS; do
 echo
 echo "==== $E ===="

 curl -s \
 -H "Cookie: token=$TOKEN" \
 "http://$IP/jsonp_$E" \
 -o "$OUT/$E.txt"

 cat "$OUT/$E.txt"
done

echo
echo "=== SEARCH IMPORTANT ==="

grep -RniE \
"signal|rsrp|rsrq|rssi|network|register|sim|apn|state|version|download|url|sha" \
"$OUT" || true

echo
echo "Saved $OUT"

