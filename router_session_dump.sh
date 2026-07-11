#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="session_dump_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== SAVE LOGIN RESPONSE ==="

curl -s \
"http://$IP/adminLogin?loginparam=%7B%22username%22%3A%22admin%22%2C%22password%22%3A%22%22%7D" \
-o "$OUT/login.jsonp"

cat "$OUT/login.jsonp"


echo
echo "=== REQUEST CGI CHALLENGE ==="

curl -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o "$OUT/challenge.txt"

cat "$OUT/challenge.txt"


echo
echo "=== SEARCH JS STATE ==="

grep -Rni \
"token\|Authrealm\|AuthQop\|nonce\|GnCount" \
. 2>/dev/null | head -100


echo
echo "DONE"
echo "$OUT"

