#!/bin/bash
clear
echo "LSW Installer"
echo "============="
echo "Engine version: V2.0"
echo "CLI version: V3 STABLE"
echo "============="

# Check for root privileges
echo "Checking for sudo permissions..."
if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run this script as root or with sudo."
    exit 1
fi

# Dependency check function
check_dependency() {
    local dep="$1"
    echo "Checking for dependency: $dep..."

    if command -v apt-get &>/dev/null; then
        if ! dpkg -s "$dep" &>/dev/null; then
            return 1
        fi
    elif command -v dnf &>/dev/null || command -v yum &>/dev/null; then
        if ! rpm -q "$dep" &>/dev/null; then
            return 1
        fi
    elif command -v pacman &>/dev/null; then
        if ! pacman -Qi "$dep" &>/dev/null; then
            return 1
        fi
    else
        echo "[!] Unsupported package manager. Please install $dep manually."
        return 2
    fi

    return 0
}

# Dependency installation function
install_dep() {
    local dep="$1"
    echo "[!] Installing $dep..."

    if command -v apt-get &>/dev/null; then
        apt-get update && apt-get install -y "$dep"
    elif command -v dnf &>/dev/null; then
        dnf install -y "$dep"
    elif command -v yum &>/dev/null; then
        yum install -y "$dep"
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm "$dep"
    else
        echo "[!] No supported package manager found. Please install $dep manually."
        return 1
    fi
}

# Main dependency logic
DEPENDENCIES=("docker.io")

for dep in "${DEPENDENCIES[@]}"; do
    if check_dependency "$dep"; then
        echo "[+] $dep is already installed."
    else
        install_dep "$dep"
    fi
done

clear
echo "============="
sudo usermod -aG docker $USER
echo "Installation complete."
echo "Press any key to boot LSW..."
read -n 1 -s
chmod +x main.sh
sudo ./main.sh