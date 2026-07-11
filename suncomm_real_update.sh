#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_real_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET JS ENGINE ==="

curl -s http://$IP/js_ajax_calls.js \
-o "$OUT/js_ajax_calls.js"

grep -n -A80 "function getAuthHeader" \
"$OUT/js_ajax_calls.js" > "$OUT/digest.txt"

cat "$OUT/digest.txt"

echo
echo "=== GET LOGIN TOKEN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

cat "$OUT/login.raw"


echo
echo "=== TRY CHECK VERSION ==="

curl -s \
-H "Referer: http://$IP/" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.raw"


echo
echo "=== RAW ==="
cat "$OUT/check.raw"


echo
echo "=== UPDATE INFO ==="

strings "$OUT/check.raw" | \
grep -iE "newVersion|downloadAddr|sha256|version"


echo
echo "Saved $OUT"
