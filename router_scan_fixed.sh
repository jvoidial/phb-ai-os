#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Suncomm Scanner (Fixed for Android/Termux) ==="

# Manual router IP (from your info: likely 192.168.0.1)
echo "Enter your router IP (try 192.168.0.1 or 192.168.100.1):"
read -r GATEWAY

SUBNET="${GATEWAY%.*}.0/24"
echo "Scanning: $SUBNET"

echo ""
echo "1. Quick Ping Scan (no netlink needed)..."
nmap -sn -T4 "$SUBNET" -oG - | grep -v "Status: Down" || echo "Nmap issue - try again"

echo ""
echo "2. Router Ports Check..."
nmap -p 80,443,22,23 "$GATEWAY" --open

echo ""
echo "3. ARP (if available)..."
ip neigh show || arp -a

echo ""
echo "=== Summary ==="
echo "Log into router at http://$GATEWAY"
echo "Username: admin"
echo "Password: admin (change immediately!)"
