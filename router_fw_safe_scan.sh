#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="fw_safe_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.txt" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== DISCOVER UPDATE FILES ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=upgrade" \
-b "token=$TOKEN" \
-o "$OUT/upgrade_reply.txt"

cat "$OUT/upgrade_reply.txt"


echo
echo "=== TRY STATUS ONLY ==="

for f in \
upgrade \
version \
checkNewVersion \
sysinfo \
deviceinfo

do
echo "--- $f ---"

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$f" \
-b "token=$TOKEN"

echo
done

echo
echo "DONE $OUT"

