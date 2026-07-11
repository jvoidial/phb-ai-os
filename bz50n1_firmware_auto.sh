#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Firmware Auto Downloader (v0.1) ==="
pkg install wget -y

echo "Visit this page in your phone browser:"
echo "https://www.suncomm.com/firmware-downloads/"
echo "Look for files starting with your Sub Name (PMN, PMNE, POEQ, PS, etc.)"

echo ""
echo "Trying more common Sub Names..."

SUBNAMES=("PMN" "PMNE" "POEQ" "PS" "PM" "POW" "PME" "PD" "PO" "PSE" "PGN")

for SUB in "${SUBNAMES[@]}"; do
  for DATE in "20260612" "20260624" "20260621"; do
    FILENAME="\( {SUB}- \){DATE}-Firmware-SUNCOMM.bin"
    URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"
    echo "Trying $FILENAME..."
    if wget --spider -q "$URL" 2>/dev/null; then
      echo "✅ Found! Downloading $FILENAME"
      wget -O "$FILENAME" "$URL"
      echo "✅ Download successful!"
      ls -lh "$FILENAME"
      echo "Transfer .bin to Downloads folder, then use Local Upgrade in router."
      exit 0
    fi
  done
done

echo "No automatic match. Please:"
echo "1. Open https://www.suncomm.com/firmware-downloads/ in browser"
echo "2. Find your Sub Name on the page and download the matching .bin"
echo "3. In router: Upgrade → Local Upgrade → Select the .bin file"
