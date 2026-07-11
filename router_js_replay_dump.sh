#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER="$1"
PASS="$2"

OUT="js_replay_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam=%7B%22username%22%3A%22$USER%22%2C%22password%22%3A%22$PASS%22%7D")

echo "$LOGIN" | tee "$OUT/login.txt"

TOKEN=$(echo "$LOGIN" | sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

echo
echo "TOKEN=$TOKEN"

echo
echo "=== TRY COOKIE SESSION ==="

curl -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-b "token=$TOKEN" \
-H "Accept: text/xml" \
-H "X-Requested-With: XMLHttpRequest" \
-o "$OUT/wan.txt"

cat "$OUT/wan.txt"

echo
echo "=== TRY CGI ROOT ==="

curl -i \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-b "token=$TOKEN" \
-H "Accept: text/xml"

echo
echo "DONE $OUT"
