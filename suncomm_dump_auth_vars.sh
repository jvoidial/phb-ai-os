#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p auth_dump

curl -s http://$IP/js/ajax_calls.js -o auth_dump/ajax_calls.js

grep -n -A80 -B20 \
"Authrealm\|Gnonce\|nonce\|loginKey\|username1\|passwd1" \
auth_dump/ajax_calls.js

