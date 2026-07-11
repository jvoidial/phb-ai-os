#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="jsloc_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET INDEX ==="

curl -s \
"http://$IP/index.html" \
-o "$OUT/index.html"

echo "=== JS REFERENCES ==="

grep -oE 'src="[^"]+\.js[^"]*"' "$OUT/index.html"

echo
echo "=== ALL FILE REFERENCES ==="

grep -oE '[A-Za-z0-9_./-]+\.js' "$OUT/index.html" | sort -u

echo
echo "Saved $OUT"

