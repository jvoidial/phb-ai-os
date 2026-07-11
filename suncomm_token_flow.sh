#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_token_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUT

echo "=== LOGIN XML ==="

curl -s \
-c $OUT/cookies.txt \
-d "username=$USER&password=$PASS" \
"http://$IP/login.cgi" \
-o $OUT/login.xml

cat $OUT/login.xml

TOKEN=$(grep -o '<token>[^<]*' $OUT/login.xml | cut -d'>' -f2)

echo
echo "TOKEN=$TOKEN"

echo "=== TOKEN COOKIE ==="

echo "token=$TOKEN" >> $OUT/cookies.txt

echo "=== GET CHALLENGE ==="

curl -s -i \
-b $OUT/cookies.txt \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o $OUT/challenge.txt

cat $OUT/challenge.txt


echo
echo "=== CURL DIGEST AUTO ==="

curl --digest \
-u "$USER:$PASS" \
-b $OUT/cookies.txt \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-v \
-o $OUT/check.xml 2>$OUT/debug.txt


echo
echo "=== RESULT ==="
cat $OUT/check.xml

grep -iE "version|download|url|sha|firmware" $OUT/check.xml || true

echo "Saved $OUT"

