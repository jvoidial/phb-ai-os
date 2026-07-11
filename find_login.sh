#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

curl -s http://$IP/js/ajax_calls.js -o ajax.js

echo "=== LOGIN ROUTES ==="
grep -n "login.cgi\|Action=\|username\|password\|Digest" ajax.js

echo "=== CONFIG ==="
curl -s http://$IP/js/config.js | head -100

