#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_patch_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM PATCH REPAIR ==="

echo "[1] Login"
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
echo "[2] Check current firmware"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/jsonp_sysinfo" \
-o "$OUT/sysinfo.txt"

cat "$OUT/sysinfo.txt"


echo
echo "[3] Clear update state"

for x in \
update \
checkNewVersion \
otaUpdate \
recovery_system
do
 echo "--- $x ---"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/jsonp_$x" \
-o "$OUT/$x.txt"

cat "$OUT/$x.txt"

done


echo
echo "[4] Reboot router"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/xml_action.cgi?method=set&module=duster&file=reset" \
-o "$OUT/reboot.txt"

cat "$OUT/reboot.txt"


echo
echo "DONE"
echo "Saved $OUT"

