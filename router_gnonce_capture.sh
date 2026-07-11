#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="gnonce_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.txt" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== FORCE CGI AUTH CHALLENGE ==="

curl --http1.0 -sS \
-D "$OUT/headers.txt" \
-o "$OUT/body.bin" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-b "token=$TOKEN"

echo
cat "$OUT/headers.txt"

echo
echo "=== BODY ==="
ls -l "$OUT/body.bin"
xxd "$OUT/body.bin" | head

echo
echo "DONE $OUT"
