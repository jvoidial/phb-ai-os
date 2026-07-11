#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="login_capture"
mkdir -p "$OUT"

curl --http1.0 --raw -i \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

echo "=== LOGIN RAW ==="
cat "$OUT/login.raw"

echo
echo "=== COOKIES ==="
grep -i "set-cookie" "$OUT/login.raw"

echo
echo "=== TOKENS ==="
grep -iE "token|key|session|nonce" "$OUT/login.raw"

