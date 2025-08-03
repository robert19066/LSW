#!/bin/bash
LSW_FLAG="/var/lib/lsw_installed"

mkdir -p "$(dirname "$LSW_FLAG")"
touch "$LSW_FLAG"


# ========== Colors ==========
NC='\033[0m'       # Reset
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BRIGHT_RED='\033[0;91m'
BRIGHT_GREEN='\033[0;92m'

# ========== Constants ==========
LSW_DIR="/usr/local/bin/lsw"
INTERFACE_SCRIPT="$LSW_DIR/interface.sh"

# ========== Signal Handling ==========
trap 'echo -e "\n${BRIGHT_RED}✘ Installation aborted by user.${NC}"; exit 1' INT

# ========== Spinner ==========
run_with_spinner() {
  local text="$1"
  local cmd="$2"

  eval "$cmd" > /tmp/lsw_spinner.log 2>&1 &
  local pid=$!
  local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  local i=0

  tput civis
  while kill -0 $pid 2>/dev/null; do
    printf "\r${CYAN}%s ${spin:$i:1}${NC}" "$text"
    sleep 0.1
    i=$(( (i + 1) % ${#spin} ))
  done
  tput cnorm

  wait $pid
  local exit_code=$?
  if [ $exit_code -eq 0 ]; then
    printf "\r${GREEN}%s ✔ Done!${NC}\n" "$text"
  else
    printf "\r${BRIGHT_RED}%s ✘ Failed!${NC} (Check /tmp/lsw_spinner.log)\n" "$text"
  fi
  return $exit_code
}

# ========== Root Check ==========
if [ "$EUID" -ne 0 ]; then
  echo -e "${YELLOW}⚠ Please run this script as root (sudo).${NC}"
  exit 1
fi

# ========== Flag Handling ==========
VERBOSE=0
for arg in "$@"; do
  case "$arg" in
    --verbose) VERBOSE=1 ;;
  esac
done

# ========== Already Installed ==========
if [ -f "$LSW_FLAG" ]; then
  echo -e "${GREEN}✔ LSW is already installed.${NC}"

  if [ -f "$INTERFACE_SCRIPT" ]; then
    chmod +x "$INTERFACE_SCRIPT"
    echo -e "${CYAN}Launching interface...${NC}"
    "$INTERFACE_SCRIPT"
  else
    echo -e "${BRIGHT_RED}interface.sh not found.${NC}"
  fi
  exit 0
fi

# ========== Prompt Install ==========
echo -e "LSW V3 "Kelvin" Instaler Script"
read -rp "$(echo -e "${CYAN}Do you want to install LSW V3? This includes Wine, Winetricks, Figlet [Y/n]: ${NC}")" install_choice
[[ "$install_choice" =~ ^[Nn]$ ]] && echo -e "${RED}Installation cancelled.${NC}" && exit 1

# ========== Detect Package Manager ==========
if command -v apt-get >/dev/null; then
  PM="apt-get"
elif command -v dnf >/dev/null; then
  PM="dnf"
elif command -v pacman >/dev/null; then
  PM="pacman"
else
  echo -e "${BRIGHT_RED}✘ Unsupported package manager.${NC}"
  exit 1
fi

# ========== Installation ==========
install_cmd() {
  case $PM in
    apt-get)
      $VERBOSE || apt-get update -qq
      DEBIAN_FRONTEND=noninteractive apt-get install -y wine winetricks figlet ${VERBOSE:+} ;;
    dnf)
      dnf install -y wine winetricks figlet ${VERBOSE:+} ;;
    pacman)
      pacman -Sy --noconfirm wine winetricks figlet ${VERBOSE:+} ;;
  esac
}

run_with_spinner "Installing dependencies" install_cmd || exit 1

# ========== Post Configuration ==========
POST_CONFIG_CMD="winetricks -q corefonts vcrun6 dotnet40 msxml6 directx9 dxvk vcrun2019 d3dx9 powershell"
run_with_spinner "Configuring Wine and Winetricks" "$POST_CONFIG_CMD" || exit 1

# ========== Finalize ==========
touch "$LSW_FLAG"
echo -e "${GREEN}✔ LSW installed successfully!${NC}"

if [ -f "$INTERFACE_SCRIPT" ]; then
  chmod +x "$INTERFACE_SCRIPT"
  echo -e "${CYAN}Launching interface...${NC}"
  "$INTERFACE_SCRIPT"
else
  echo -e "${BRIGHT_RED}interface.sh not found. Please ensure it exists.${NC}"
fi
