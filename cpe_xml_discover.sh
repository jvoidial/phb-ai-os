#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="xml_discover_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

for x in \
wan \
wifi \
lan \
device \
deviceinfo \
sysinfo \
version \
status \
software \
firmware \
upgrade \
checknewversion \
network \
mobile \
info \
config
do

echo "==== $x ===="

curl --http1.0 -s \
"http://$IP/jsonp_$x" \
-o "$OUT/$x.txt"

printf "size: "
wc -c "$OUT/$x.txt"

strings "$OUT/$x.txt" | head -20

done

echo "=== FIND ANY XML CALLS ==="

grep -RniE \
"jsonp_|xml_action|checkNewVersion|upgrade|firmware|download" \
. 2>/dev/null | head -100

echo "DONE $OUT"

