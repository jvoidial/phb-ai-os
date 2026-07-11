#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="login_extract_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

read -p "Username: " USER
read -s -p "Password: " PASS
echo

PARAM=$(python3 - <<PY
import json
print(json.dumps({"username":"$USER","password":"$PASS"}))
PY
)

echo "=== CALL ADMIN LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam=$(python3 -c "import urllib.parse;print(urllib.parse.quote('''$PARAM'''))")" \
-o "$OUT/reply.txt"

cat "$OUT/reply.txt"

echo
echo "=== EXTRACT ==="

grep -oi \
"loginkey\|token\|status\|success" \
"$OUT/reply.txt"

echo
echo "=== DONE ==="
echo "$OUT"

