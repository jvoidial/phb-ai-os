#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT=session_$(date +%Y%m%d_%H%M%S)
mkdir -p $OUT

echo "=== LOGIN ==="

curl -i -c $OUT/cookies.txt \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o $OUT/login.txt

cat $OUT/login.txt

echo
echo "=== COOKIES ==="
cat $OUT/cookies.txt

echo
echo "=== AUTH VARIABLES ==="

curl -b $OUT/cookies.txt \
"http://$IP/js/ajax_calls.js" \
-o $OUT/ajax_calls.js

grep -n -A60 \
"function getAuthHeader" \
$OUT/ajax_calls.js

