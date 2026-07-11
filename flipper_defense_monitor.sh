#!/data/data/com.termux/files/usr/bin/bash

echo "=== Theoretical bz50n1 Flipper Zero Defense Monitor ==="
echo "Run while connected to your main Wi-Fi. Theoretical only."

# Router IP
GATEWAY="192.168.0.1"
SUBNET="192.168.0.0/24"
YOUR_MAC="50:05:6e:ae:54:01"  # Your phone MAC

echo "Monitoring router: $GATEWAY"
echo "Your MAC: $YOUR_MAC"
echo ""

for i in {1..5}; do  # Run 5 quick scans
  echo "=== Scan $i / 5 @ $(date) ==="

  # Live devices
  echo "Live Devices:"
  nmap -sn -T4 "$SUBNET" -oG - | grep "Status: Up"

  # Router ports (SSH open = high risk)
  echo -e "\nOpen Ports on Router:"
  nmap -p 22,80,443 "$GATEWAY" --open

  # ARP (limited in rootless)
  ip neigh show 2>/dev/null | grep -E '192.168|lladdr' || echo "ARP limited - use router UI"

  # Theoretical rogue AP detection (same SSID different BSSID - manual check needed)
  echo "Rogue AP check: Look for duplicate SSIDs with different BSSIDs (Flipper Evil Portal)"
  echo "Use Wi-Fi analyzer app on phone for this."

  echo "-----------------------------------"
  sleep 8  # Pause between scans
done

echo ""
echo "=== Theoretical Defense Summary ==="
echo "1. Log into http://$GATEWAY → admin/admin → CHANGE PASSWORDS"
echo "2. Wi-Fi settings → New strong WPA3 password (breaks Evil Portals)"
echo "3. Disable: SSH, Remote Management, WPS, UPnP"
echo "4. Enable MAC Filtering + whitelist your MAC"
echo "5. Firmware update via Suncomm site (match Sub Name from System Info)"
echo "6. Re-run scan after changes. Only your devices should appear."
echo ""
echo "If attacks continue: Factory reset router + strong config."
