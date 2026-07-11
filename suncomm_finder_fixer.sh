#!/data/data/com.termux/files/usr/bin/bash

IP=${IP:-192.168.0.1}
USER=$1
PASS=$2

OUT="suncomm_fix_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM FINDER/FIXER ==="

echo "[1] Pull index"
curl -s "http://$IP/index.html" -o "$OUT/index.html"

echo "[2] Find JS"
grep -oE 'src="[^"]+\.js"' "$OUT/index.html" | tee "$OUT/js_refs.txt"

echo "[3] Pull JS"
while read -r j; do
    f=$(echo "$j" | cut -d'"' -f2)
    name=$(basename "$f")
    curl -s "http://$IP/${f#../}" -o "$OUT/$name"
done < "$OUT/js_refs.txt"

echo "[4] Find update engine"
grep -RniE \
"onLineUpdate|onlineUpdate|checkNewVersion|downloadAddr|sha256sum|xml_action.cgi|upgrade" \
"$OUT" > "$OUT/update_engine.txt"

cat "$OUT/update_engine.txt"

echo "[5] Capture live nonce"

python3 - <<PY > "$OUT/challenge.txt"
import socket
s=socket.socket()
s.connect(("$IP",80))
req="""GET /cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion HTTP/1.0
Host: $IP

"""
s.send(req.encode())
data=b""
while True:
    x=s.recv(4096)
    if not x: break
    data+=x
print(data.decode(errors="ignore"))
PY

cat "$OUT/challenge.txt"

echo "[6] Browser-style auth test"
curl --digest \
-u "$USER:$PASS" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-v \
-o "$OUT/version.raw"

echo
echo "=== RESULT ==="
grep -iE "version|url|sha|upgrade|firmware" "$OUT/version.raw" || true

echo
echo "Saved:"
echo "$OUT"
