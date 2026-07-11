#!/data/data/com.termux/files/usr/bin/bash

IP="192.168.0.1"
USER="$1"
PASS="$2"

OUT="cpe_auto_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== CPE AUTO UPDATE DISCOVERY ==="

echo "[1] Download UI JS..."
for f in js/ajax_calls.js js/settings.js js/config.js
do
  curl -s "http://$IP/$f" -o "$OUT/$(echo $f | tr '/' '_')"
done

echo "[2] Find auth/update logic..."
grep -RniE \
"getAuthHeader|WWW-Authenticate|checkNewVersion|downloadAddr|sha256sum|onlineUpdate" \
"$OUT" > "$OUT/findings.txt"

cat "$OUT/findings.txt"

echo
echo "[3] Get digest challenge..."
curl --http1.0 -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/challenge.raw"

grep -i "www-authenticate" "$OUT/challenge.raw"

echo
echo "[4] Try normal digest..."
curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/checkNewVersion.raw"

echo
echo "=== RESULT ==="

if [ -s "$OUT/checkNewVersion.raw" ]; then
  strings "$OUT/checkNewVersion.raw"

  echo
  echo "=== UPDATE DATA ==="
  strings "$OUT/checkNewVersion.raw" | \
  grep -iE "state|newVersion|downloadAddr|sha256|version|url"

else
  echo "No update XML returned"
fi

echo
echo "Saved:"
echo "$OUT"

