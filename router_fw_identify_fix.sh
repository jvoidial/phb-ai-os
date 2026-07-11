#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="fw_ident_fix_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.txt" | cut -d">" -f2)

echo "TOKEN=$TOKEN"

for f in sysinfo deviceinfo version status; do
 echo
 echo "==== $f ===="

 curl --http1.0 \
 --ignore-content-length \
 -sS \
 "http://$IP/xml_action.cgi?method=get&module=duster&file=$f" \
 -b "token=$TOKEN" \
 -o "$OUT/$f.bin"

 ls -l "$OUT/$f.bin"

 echo "--- strings ---"
 strings "$OUT/$f.bin" | head -30
done

echo
echo "Saved $OUT"
