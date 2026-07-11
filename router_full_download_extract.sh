#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="router_full_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== 1 DOWNLOAD MAIN UI ==="

curl -s \
"http://$IP/html/main.html" \
-o "$OUT/main.html"

echo "saved $OUT/main.html"


echo
echo "=== 2 EXTRACT JS LINKS ==="

grep -oE 'src="[^"]+\.js[^"]*"' "$OUT/main.html" \
| sed 's/src="//;s/"//' \
> "$OUT/js_list.txt"

cat "$OUT/js_list.txt"


echo
echo "=== 3 DOWNLOAD JS ==="

while read -r JS
do
    FILE=$(basename "$JS")
    echo "GET $JS"

    curl -s \
    "http://$IP/html/$JS" \
    -o "$OUT/$FILE"

done < "$OUT/js_list.txt"


echo
echo "=== 4 SEARCH AUTH ==="

grep -Rni \
"Digest\|xml_action\|adminLogin\|getAuthHeader\|loginKey\|token\|username\|passwd" \
"$OUT" 2>/dev/null | head -200


echo
echo "=== 5 DONE ==="
echo "Folder: $OUT"

