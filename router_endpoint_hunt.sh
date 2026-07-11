#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p endpoint_hunt

echo "=== Scan JS for URLs ==="

grep -RhoE \
"/[A-Za-z0-9_./?=&-]+" \
auth_discovery \
| sort -u \
> endpoint_hunt/urls.txt


cat endpoint_hunt/urls.txt


echo
echo "=== Probe endpoints ==="

while read U
do
[ -z "$U" ] && continue

echo "---- $U ----"

curl -s -i \
"http://$IP$U" \
| head -20

done < endpoint_hunt/urls.txt

echo DONE
