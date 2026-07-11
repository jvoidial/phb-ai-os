#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p auth_discovery

echo "=== MAIN HTML SEARCH ==="

curl -s \
"http://$IP/html/main.html" \
-o auth_discovery/main.html

grep -Rni \
"realm\|nonce\|token\|loginKey\|Auth\|Digest\|salt\|challenge" \
auth_discovery/main.html


echo
echo "=== ALL JS DOWNLOAD ==="

grep -oE 'src="[^"]+\.js"' auth_discovery/main.html |
cut -d'"' -f2 > auth_discovery/js.txt


while read J
do
[ -z "$J" ] && continue
echo "GET $J"
curl -s "http://$IP$J" \
-o "auth_discovery/$(basename $J)"
done < auth_discovery/js.txt


echo
echo "=== SEARCH EVERYTHING ==="

grep -Rni \
"nonce\|realm\|Authrealm\|Gnonce\|getAuthHeader\|adminLogin\|token\|loginKey" \
auth_discovery

echo DONE
