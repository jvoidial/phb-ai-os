#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="version_hunt_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

for f in \
version \
Version \
device \
deviceinfo \
sysinfo \
software \
firmware \
upgrade \
checkNewVersion \
newVersion \
update \
upgradeVersion
do
echo "=== $f ==="

curl --http1.0 -s \
"http://$IP/xml_action.cgi?method=get&file=$f" \
-o "$OUT/$f.txt"

echo "SIZE:"
wc -c "$OUT/$f.txt"

strings "$OUT/$f.txt" | head -30

done


echo "=== SEARCH UPDATE URLS ==="

grep -RniE \
"http|https|download|firmware|version|upgrade|bin|img|rom|url" \
"$OUT" 2>/dev/null

echo "DONE $OUT"

