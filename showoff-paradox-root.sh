#!/data/data/com.termux/files/usr/bin/bash
clear

echo "================================================================"
echo "          PHB PARADOX ROOTLESS ALPINE v2.0"
echo "          Semi-Root Container | Rootless Domination"
echo "================================================================"
echo ""

echo "[+] Activating Paradox Engine..."
source \~/.paradox_helper.sh 2>/dev/null || echo "Paradox already active"

echo "[+] Entering Alpine Semi-Root Environment..."
echo ""

proot-distro login paradox-root -- bash -c '
echo "✅ Paradox Alpine Semi-Root Activated"
echo "whoami → $(whoami)"
echo "id     → $(id)"
echo "uname  → $(uname -a)"
echo ""

echo "=== Installed Tools ==="
apk update >/dev/null 2>&1
apk list --installed | head -12 || echo "Basic Alpine ready"

echo ""
echo "=== System Info ==="
neofetch 2>/dev/null || {
    echo "Installing neofetch for better look..."
    apk add neofetch 2>/dev/null
    neofetch
}

echo ""
echo "🔥 Rootless but running full Alpine as root"
echo "You can now install anything with: apk add <package>"
echo "Example: apk add git curl ffmpeg htop"
echo ""

PS1="\[\e[1;31m\][root@paradox-alpine]\[\e[0m\] # "
exec bash --login
'
