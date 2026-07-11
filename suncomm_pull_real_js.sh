#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="realjs_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

for f in ajax_calls.js settings.js md5.js config.js
do
echo "GET $f"

curl --digest \
-u "$USER:$PASS" \
-s \
"http://$IP/js/$f" \
-o "$OUT/$f"

done

echo
echo "=== UPDATE FUNCTIONS ==="

grep -RniE \
"checkNewVersion|onlineUpdate|downloadAddr|sha256|upgrade|Upload|getAuthHeader" \
"$OUT"

echo
echo "Saved $OUT"

