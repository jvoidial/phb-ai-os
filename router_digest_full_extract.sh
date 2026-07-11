#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="digest_extract_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== DOWNLOAD AUTH SOURCES ==="

for f in ajax_calls.js ajax.js menu.js settings.js network.js wifi.js lan.js; do
 echo "GET $f"
 curl -s "http://$IP/js/$f" -o "$OUT/$f"
done

echo
echo "=== DIGEST DATA ==="

grep -Rni \
"realm\|nonce\|qop\|getAuthHeader\|xml_action.cgi\|username\|passwd\|doLogin" \
"$OUT"

echo
echo "=== CGI CHECK ==="

curl -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
| head -30

echo
echo "=== DONE ==="
echo "$OUT"
