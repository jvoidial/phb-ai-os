#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p router_check

echo "=== ROUTER PAGE ==="
curl -s "http://$IP/" -o router_check/index.html

echo "=== VERSION SEARCH ==="
grep -Rni "version\|firmware\|build\|model" router_check browser_auto 2>/dev/null | head -50

echo
echo "=== CGI ENDPOINTS ==="
grep -Rni "xml_action.cgi" browser_auto/ajax_calls.js | head -40

echo
echo "=== DIGEST CONFIG ==="
grep -Rni "Authrealm\|Gnonce\|nonce\|AuthQop" browser_auto/ajax_calls.js

echo DONE
