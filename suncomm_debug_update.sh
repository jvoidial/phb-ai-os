#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_debug_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

AUTH=$(cat suncomm_browser_fix_*/digest_header.txt | tail -1)

echo "=== AUTH ==="
echo "$AUTH"

echo "=== REQUEST ==="

curl --http1.0 \
-i \
-H "Authorization: $AUTH" \
-H "Accept: */*" \
-H "User-Agent: Mozilla/5.0" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/response.txt" \
-v 2>"$OUT/curl.log" || true

echo
echo "=== RESPONSE ==="
cat "$OUT/response.txt"

echo
echo "=== CURL LOG ==="
cat "$OUT/curl.log"

echo
echo "Saved $OUT"

