#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_flash_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM FLASH UPDATE ==="

echo "[1] Pull firmware manifest"

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
--ignore-content-length \
-s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml"

echo
echo "=== RAW ==="
cat "$OUT/check.xml"

echo
echo "=== PARSE ==="

VERSION=$(grep -oP '(?<=newVersion>).*?(?=<)' "$OUT/check.xml")
URL=$(grep -oP '(?<=downloadAddr>).*?(?=<)' "$OUT/check.xml")
SHA=$(grep -oP '(?<=sha256sum>).*?(?=<)' "$OUT/check.xml")

echo "VERSION=$VERSION"
echo "URL=$URL"
echo "SHA256=$SHA"

if [ -z "$URL" ]; then
 echo "No firmware URL found - router says no update or auth failed"
 exit
fi


echo
echo "[2] TRIGGER ONLINE UPDATE"

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
"http://$IP/onlineUpdate?updateParam={\"newVersion\":\"$VERSION\",\"downloadAddr\":\"$URL\",\"sha256sum\":\"$SHA\"}" \
-o "$OUT/update_result.txt"

echo
cat "$OUT/update_result.txt"

echo
echo "DONE"
echo "$OUT"

