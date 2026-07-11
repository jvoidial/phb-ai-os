#!/data/data/com.termux/files/usr/bin/bash

echo "=== AUTH STATE ==="

grep -n \
"Authrealm *=\|AuthQop *=\|Authcount *=\|nonce *=\|Gnonce *=\|username *=\|passwd *=" \
ajax.js

echo
echo "=== FUNCTIONS ==="

grep -n \
"getAuthHeader\|setAuth\|initAuth\|auth" \
ajax.js | head -80

