#!/data/data/com.termux/files/usr/bin/bash

echo "=== Suncomm/OSCO 5G Router Network Scanner (Termux Rootless) ==="
echo "Run this while connected to your router's Wi-Fi or LAN."

# Detect gateway/router IP
GATEWAY=$(ip route | grep default | awk '{print $3}' | head -n1)
if [ -z "$GATEWAY" ]; then
  echo "Could not detect gateway. Enter router IP (e.g. 192.168.100.1):"
  read GATEWAY
fi

SUBNET="${GATEWAY%.*}.0/24"
echo "Using Router/Gateway: $GATEWAY"
echo "Scanning subnet: $SUBNET"
echo ""

# Quick ARP scan for live devices (fast)
echo "1. ARP Scan for Connected Devices..."
arp -a
echo ""
ip neigh show
echo ""

# Nmap host discovery (more reliable)
echo "2. Nmap Host Discovery Scan..."
nmap -sn -T4 "$SUBNET" -oG - | grep -v "Status: Down"

echo ""
echo "3. Router-Specific Check (Admin Interface)..."
nmap -p 80,443,23,22 "$GATEWAY" --open

echo ""
echo "4. Detailed Device Scan (MAC + Vendor)..."
nmap -sn --script=snmp-info "$SUBNET" 2>/dev/null || echo "SNMP scan skipped."

echo ""
echo "=== Results Summary ==="
echo "Unknown devices? Note their MAC/IP from above."
echo "Next steps:"
echo "  - Log into router: http://$GATEWAY (admin/admin)"
echo "  - Change Wi-Fi password → boots everyone"
echo "  - Block by MAC in Client List"
echo "  - Update firmware for CVE patches"

echo "Run 'bash router_scan.sh' again after changes."
