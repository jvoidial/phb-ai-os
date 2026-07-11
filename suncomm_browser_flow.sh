#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_browser_flow_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN TOKEN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

echo
echo "=== DOWNLOAD JS ==="

curl -s \
"http://$IP/js/ajax_calls.js" \
-o "$OUT/ajax_calls.js"

curl -s \
"http://$IP/js/settings.js" \
-o "$OUT/settings.js"

echo
echo "=== BUILD AUTH VARIABLES ==="

grep -n \
"Authrealm\|AuthQop\|Gnonce\|nonce\|getAuthHeader" \
"$OUT/ajax_calls.js"

echo
echo "=== CHECK VERSION (browser path) ==="

curl --http1.0 \
-H "User-Agent: Mozilla/5.0" \
-s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml" \
-w "%{http_code}\n" || true

cat "$OUT/check.xml"

echo
echo "=== DONE ==="
echo "$OUT"
