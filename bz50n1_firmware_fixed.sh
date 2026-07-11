#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Firmware Auto Downloader (Fixed) ==="
pkg install wget -y

echo "Common Sub Names for bz50n1 (from Suncomm site):"
echo "PMN, PMNE, POEQ, PS, PSE, PM, POW, POWE, PME, PD, PDE, PO, PGN, PGNE"

read -p "Enter your EXACT Sub Name (check System Info carefully): " SUBNAME

if [ -z "$SUBNAME" ]; then
  echo "Sub Name is required!"
  exit 1
fi

echo "Searching for latest firmware for $SUBNAME..."

DATES=("20260624" "20260612" "20260621" "20260622")

for DATE in "${DATES[@]}"; do
  FILENAME="\( {SUBNAME}- \){DATE}-Firmware-SUNCOMM.bin"
  URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"
  echo "Trying $FILENAME..."
  
  if wget --spider -q "$URL" 2>/dev/null; then
    echo "✅ Found! Downloading $FILENAME"
    wget -O "$FILENAME" "$URL"
    echo "✅ Download successful!"
    ls -lh "$FILENAME"
    echo ""
    echo "✅ Transfer this .bin file to your phone's Downloads folder."
    echo "Then go to router → Upgrade → Local Upgrade → Select the file → Upgrade"
    exit 0
  fi
done

echo "❌ No exact match found for $SUBNAME."
echo "Please manually open this link in browser:"
echo "https://www.suncomm.com/firmware-downloads/"
echo "Find the file starting with your Sub Name and download it."
