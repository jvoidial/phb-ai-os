#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_recovery_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM RECOVERY ==="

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


echo "[2] Device info"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o "$OUT/sysinfo.xml"

cat "$OUT/sysinfo.xml"


echo
echo "[3] Network checks"

for F in wan internetconn datausagestatus esim_status; do
echo "---- $F ----"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=$F" \
-o "$OUT/$F.xml"

cat "$OUT/$F.xml"

done


echo
echo "[4] OTA check"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/jsonp_checkNewVersion" \
-o "$OUT/ota.txt"

cat "$OUT/ota.txt"


echo
echo "[5] Reboot"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=set&module=duster&file=reset" \
-o "$OUT/reset.txt"

cat "$OUT/reset.txt"


echo
echo "=== DONE ==="
echo "Saved $OUT"

