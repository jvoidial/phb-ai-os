#!/data/data/termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_browser_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "[1] Pull update XML like browser"

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml" \
--ignore-content-length \
|| true

echo "[2] Raw"
cat "$OUT/check.xml" 2>/dev/null

echo
echo "[3] Extract"

NEW=$(grep -oP '(?<=newVersion>).*?(?=<)' "$OUT/check.xml")
URL=$(grep -oP '(?<=downloadAddr>).*?(?=<)' "$OUT/check.xml")
HASH=$(grep -oP '(?<=sha256sum>).*?(?=<)' "$OUT/check.xml")

echo "VERSION=$NEW"
echo "URL=$URL"
echo "SHA256=$HASH"

echo
echo "[4] Trigger online update"

if [ -n "$URL" ]; then

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
-G \
"http://$IP/onlineUpdate" \
--data-urlencode "updateParam={\"newVersion\":\"$NEW\",\"downloadAddr\":\"$URL\",\"sha256sum\":\"$HASH\"}"

echo
echo "UPDATE SENT"

else

echo "No update manifest returned"

fi

echo "Saved $OUT"
