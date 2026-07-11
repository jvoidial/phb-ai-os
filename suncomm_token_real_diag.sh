#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN=$1

OUT="suncomm_real_diag_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

FILES="
sysinfo
wan
internetconn
checkNewVersion
otaUpdate
recovery_system
"

for F in $FILES; do
 echo
 echo "==== $F ===="

 curl -s \
 -H "Cookie: token=$TOKEN" \
 "http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=$F" \
 -o "$OUT/$F.xml"

 cat "$OUT/$F.xml"
done

echo
echo "=== FIND ==="
grep -RniE "state|version|download|url|sha|rsrp|rsrq|signal|sim|apn" "$OUT" || true

echo "Saved $OUT"
