#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Suncomm/OSCO Scanner ==="

# Try common router IPs for this model
for IP in "192.168.0.1" "192.168.100.1" "192.168.1.1"; do
  if ping -c 1 -W 2 "$IP" >/dev/null 2>&1; then
    GATEWAY="$IP"
    echo "✅ Found router at $GATEWAY"
    break
  fi
done

if [ -z "$GATEWAY" ]; then
  echo "Enter router IP manually (most likely 192.168.0.1):"
  read -r GATEWAY
fi

SUBNET="${GATEWAY%.*}.0/24"
echo "Scanning subnet: $SUBNET"

echo ""
echo "1. Live Devices (Ping Scan)..."
nmap -sn -T4 "$SUBNET" -oG - | grep -E "Status: Up" || echo "Nmap scan running..."

echo ""
echo "2. Router Admin Ports..."
nmap -p 80,443,22,23 "$GATEWAY" --open -T4

echo ""
echo "3. ARP Neighbors..."
ip neigh show | grep -E '192.168|lladdr' || arp -a

echo ""
echo "=== Security Recommendations for bz50n1 ==="
echo "1. Open browser → http://$GATEWAY"
echo "2. Login: admin / admin → CHANGE IMMEDIATELY"
echo "3. Go to Wi-Fi settings → Set new strong password (WPA3) → This boots ALL devices"
echo "4. Check Connected Devices / Client List / Station List → Block unknowns"
echo "5. Enable MAC Filter (whitelist your devices)"
echo "6. System → Upgrade Firmware (match your Sub Name from System Info)"

echo "Run again after changes."
