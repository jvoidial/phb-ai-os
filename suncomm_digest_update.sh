#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_final_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET DIGEST CHALLENGE ==="

curl --http1.0 --raw -D "$OUT/headers.txt" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/body.txt" || true

echo
echo "=== HEADERS ==="
cat "$OUT/headers.txt"

REALM=$(grep -i "WWW-Authenticate" "$OUT/headers.txt" | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i "WWW-Authenticate" "$OUT/headers.txt" | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

echo "REALM=$REALM"
echo "NONCE=$NONCE"

echo
echo "=== UPDATE CHECK ==="

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.raw" \
-v || true

echo
echo "=== RESULT ==="
cat "$OUT/check.raw" 2>/dev/null
echo
echo "Saved $OUT"
