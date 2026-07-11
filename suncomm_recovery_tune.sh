#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_recovery_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM RECOVERY CHECK ==="

echo "[1] Login JSONP"

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo
echo "TOKEN=$TOKEN"


echo
echo "[2] Device info"

curl -s \
"http://$IP/jsonp_sysinfo" \
-o "$OUT/sysinfo.txt"

cat "$OUT/sysinfo.txt"


echo
echo "[3] WAN/mobile"

curl -s \
"http://$IP/jsonp_wan" \
-o "$OUT/wan.txt"

cat "$OUT/wan.txt"


echo
echo "[4] Internet connection"

curl -s \
"http://$IP/jsonp_internetconn" \
-o "$OUT/internet.txt"

cat "$OUT/internet.txt"


echo
echo "[5] UPnP status (read)"

curl -s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=upnp" \
-o "$OUT/upnp.txt"

cat "$OUT/upnp.txt"


echo
echo "[6] DNS test from router"

curl -s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o "$OUT/dns.txt"

grep -iE "dns|gateway|ip|state" "$OUT/dns.txt"


echo
echo "=== DONE ==="
echo "Saved $OUT"

