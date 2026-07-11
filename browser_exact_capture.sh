#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p capture

echo "[1] Save current JS endpoint list"

grep -Rni \
"GetSyncXML\|GetNetworkScanRetXml\|xml_action.cgi?method=get" \
browser_auto \
> capture/endpoints.txt

cat capture/endpoints.txt


echo
echo "[2] Try exact browser headers"

curl -v \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=glFbnWYH1offS0Zf0NgbRKCwZnHUSly8" \
-H "User-Agent: Mozilla/5.0" \
-H "Accept: */*" \
-H "Accept-Language: en-US,en;q=0.9" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Connection: keep-alive" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s)" \
--trace-ascii capture/exact_trace.txt \
-o capture/exact.bin \
--ignore-content-length


echo
echo "[3] Result"

ls -lh capture/exact.bin capture/exact_trace.txt

echo "--- TRACE ---"
cat capture/exact_trace.txt

echo "--- STRINGS ---"
strings capture/exact.bin

