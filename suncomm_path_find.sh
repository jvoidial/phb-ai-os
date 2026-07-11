#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="paths_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

for f in \
index.html \
main.html \
js/js_ajax_calls.js \
../js/js_ajax_calls.js \
cgi-bin/js_ajax_calls.js \
static/js_ajax_calls.js \
assets/js_ajax_calls.js
do
echo "TEST $f"
curl -s -w "%{http_code} %{size_download}\n" \
"http://$IP/$f" \
-o "$OUT/$(echo $f | tr '/' '_')"
done

echo "DONE $OUT"
