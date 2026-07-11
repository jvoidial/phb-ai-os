#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="fw_probe_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$1\",\"password\":\"$2\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.txt" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== SEARCH FIRMWARE WORDS FROM JS ==="

grep -Rni \
"upgrade\|firmware\|upload\|download\|Action=Upload\|Action=Download\|bin\|img\|rom" \
digest_extract_* 2>/dev/null | head -100

echo
echo "=== COMMON UPDATE ENDPOINTS ==="

for x in \
"/upgrade.cgi" \
"/upgrade" \
"/firmware.cgi" \
"/upload.cgi" \
"/cgi/upload.cgi" \
"/cgi-bin/upgrade.cgi" \
"/xml_action.cgi?method=get&module=duster&file=upgrade"
do
 echo "TEST $x"
 curl -i -s \
 "http://$IP$x" \
 -b "token=$TOKEN" \
 | head -8
done

echo
echo "DONE $OUT"
