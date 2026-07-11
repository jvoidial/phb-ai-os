#!/data/data/com.termux/files/usr/bin/bash

IP=${IP:-192.168.0.1}
USER=$1
PASS=$2

OUT="suncomm_update_hunt_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM UPDATE HUNTER ==="

echo "[1] Device info"
for f in sysinfo system device info router; do
 curl -s \
 "http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=$f" \
 -o "$OUT/$f.xml"
done

grep -RniE "model|hw|sw|imei|version|build" "$OUT" || true


echo
echo "[2] Login token"

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o "$OUT/login.txt"

cat "$OUT/login.txt"


TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo "TOKEN=$TOKEN"


echo
echo "[3] Try all update endpoints"

for ep in \
checkNewVersion \
onlineUpdate \
upgrade \
update \
firmware \
versionCheck
do

echo "--- $ep ---"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=$ep" \
-o "$OUT/$ep.txt"

cat "$OUT/$ep.txt"

done


echo
echo "[4] Search results"

grep -RniE \
"download|url|sha|md5|version|firmware|state" \
"$OUT" || true


echo
echo "Saved:"
echo "$OUT"

