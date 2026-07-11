#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="nonce_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== RAW 401 CAPTURE ==="

curl -i --http1.0 \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/raw.txt"

cat "$OUT/raw.txt"

echo
echo "=== SEARCH NONCE/REALM ==="

grep -iE "nonce|realm|digest|www-authenticate" "$OUT/raw.txt"

echo
echo "Saved $OUT"
