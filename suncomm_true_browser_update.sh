#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_true_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUT

echo "=== LOGIN ==="

curl -s \
-c $OUT/cookies.txt \
-d "postlogin={username:$USER,password:$PASS}" \
"http://$IP/login.cgi" \
-o $OUT/login.txt

cat $OUT/login.txt


echo "=== CHECK VERSION (curl digest + cookies) ==="

curl --digest \
-u "$USER:$PASS" \
-b $OUT/cookies.txt \
-c $OUT/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-v \
-o $OUT/check.xml 2>$OUT/curl.log


echo "=== RESPONSE ==="
cat $OUT/check.xml

echo
echo "=== FOUND ==="

grep -iE \
"version|download|url|sha|firmware|state|newVersion" \
$OUT/check.xml || true

echo "Saved $OUT"

