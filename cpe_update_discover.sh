#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="update_discover_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== CHECK NEW VERSION ==="

curl --http1.0 -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/checkNewVersion.raw"

echo
echo "=== RAW ==="
cat "$OUT/checkNewVersion.raw"

echo
echo "=== SEARCH URLS ==="
grep -iE \
"downloadAddr|url|server|version|firmware|newVersion|file" \
"$OUT/checkNewVersion.raw"

echo
echo "DONE $OUT"

