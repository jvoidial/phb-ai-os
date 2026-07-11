#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_update_final_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== CHECK VERSION ==="

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml"

echo "=== RAW ==="
cat "$OUT/check.xml"

VERSION=$(grep -oP '(?<=newVersion>).*?(?=<)' "$OUT/check.xml")
URL=$(grep -oP '(?<=downloadAddr>).*?(?=<)' "$OUT/check.xml")
HASH=$(grep -oP '(?<=sha256sum>).*?(?=<)' "$OUT/check.xml")

echo
echo "VERSION=$VERSION"
echo "URL=$URL"
echo "SHA256=$HASH"

if [ -z "$URL" ]; then
 echo "No update available or auth failed"
 exit
fi


echo
echo "=== SEND UPDATE ==="

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
-X GET \
"http://$IP/onlineUpdate?updateParam={\"newVersion\":\"$VERSION\",\"downloadAddr\":\"$URL\",\"sha256sum\":\"$HASH\"}" \
-o "$OUT/update.reply"


echo
echo "=== REPLY ==="
cat "$OUT/update.reply"

echo
echo "DONE"
echo "$OUT"

