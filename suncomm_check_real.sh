#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_check_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET CHALLENGE ==="

curl -s -D "$OUT/headers.txt" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/challenge.txt"

cat "$OUT/headers.txt"

echo
echo "=== DIGEST CHECK ==="

curl --digest \
-u "$USER:$PASS" \
-s \
-D "$OUT/ok_headers.txt" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml"

echo
echo "=== XML ==="

cat "$OUT/check.xml"

echo
echo "=== PARSED ==="

grep -iE "version|download|url|sha|firmware|state" "$OUT/check.xml"

echo
echo "Saved $OUT"
