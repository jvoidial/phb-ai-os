#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_net_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo "TOKEN=$TOKEN"

echo
echo "=== STATUS ==="

for F in wan internetconn sysinfo firewall upnp nat portmap; do
 echo "---- $F ----"
 curl -s \
 -H "Cookie: token=$TOKEN" \
 "http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=$F" \
 -o "$OUT/$F.txt"

 cat "$OUT/$F.txt"
done


echo
echo "=== LOOK FOR FEATURES ==="

grep -RniE \
"upnp|port|nat|firewall|dmz|dns|mtu|ipv4|gateway|vpn" \
"$OUT" || true


echo "Saved $OUT"
