#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Firmware Automation Script (Termux) ==="
echo "First, find your exact Sub Name in router System Info / About Router!"

GATEWAY="192.168.0.1"
echo "Open browser and go to: http://$GATEWAY"
echo "Login → About Router / System Info → Look for 'Sub Name' (e.g. PMN, PMNE, POEQ, PS...)"

echo ""
echo "Common latest firmware files (June 2024/2026):"
echo "PMN-20260612-Firmware-SUNCOMM"
echo "PMNE-20260612-Firmware-SUNCOMM"
echo "POEQ-20260612-Firmware-SUNCOMM"
echo "PS-20260612-Firmware-SUNCOMM"

echo ""
read -p "Enter your exact Sub Name (e.g. PMN): " SUBNAME

if [ -z "$SUBNAME" ]; then
  echo "Sub Name required! Check router page again."
  exit 1
fi

FILENAME="${SUBNAME}-20260612-Firmware-SUNCOMM.bin"
URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"  # Adjust if needed

echo "Downloading $FILENAME ..."
pkg install wget -y
wget -O "$FILENAME" "$URL" || echo "Download failed - try manual download from https://www.suncomm.com/firmware-downloads/"

ls -lh "$FILENAME" 2>/dev/null && echo "✅ Firmware downloaded! Transfer to phone Downloads if needed."

echo ""
echo "=== NEXT STEPS IN ROUTER UI ==="
echo "1. Change Wi-Fi password first (My Wi-Fi) → Reboot"
echo "2. Go to Upgrade → Local Upgrade"
echo "3. Choose the downloaded .bin file"
echo "4. Click Upgrade (do NOT unplug!)"
echo "5. After update, disable SSH, enable MAC filter, etc."

echo "Run this script again if needed."
