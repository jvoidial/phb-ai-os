#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="login_find_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUT

echo "=== FIND LOGIN ENDPOINTS ==="

curl -s http://$IP/js/ajax_calls.js -o $OUT/ajax_calls.js
curl -s http://$IP/js/settings.js -o $OUT/settings.js
curl -s http://$IP/js/config.js -o $OUT/config.js

grep -RniE \
"login.cgi|postlogin|loginKey|token|blog|username|password" \
$OUT

echo
echo "=== TRY COMMON LOGIN ==="

for x in login.cgi cgi/login.cgi xml_action.cgi cgi/xml_action.cgi; do
 echo "--- $x ---"
 curl -i -s \
 "http://$IP/$x" \
 -o "$OUT/$x.txt"

 head -20 "$OUT/$x.txt"
done

echo "Saved $OUT"
