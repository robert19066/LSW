#!/bin/bash
set -euo pipefail

# Paths
CONFIG_FILE="./compose.yml"
LOG_FILE="./lsw.log"

# Docker Compose detection
DOCKER_COMPOSE=$(command -v docker-compose || echo "docker compose")

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Docker check
check_docker() {
    if ! docker info &>/dev/null; then
        echo -e "${RED}Docker is not running or accessible.${NC}"
        exit 1
    fi
}

# Start VM
start_lsw() {
    echo -e "${CYAN}Starting Windows VM...${NC}"
    log "Starting Windows VM"
    $DOCKER_COMPOSE -f "$CONFIG_FILE" down --volumes &>/dev/null || true
    $DOCKER_COMPOSE -f "$CONFIG_FILE" up -d
    echo -e "${GREEN}✓ VM started!${NC}"
    echo -e "${YELLOW}Web interface: http://localhost:8006${NC}"
    echo -e "${YELLOW}RDP available on localhost:3389${NC}"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}

# Stop VM
stop_lsw() {
    echo -e "${CYAN}Stopping Windows VM...${NC}"
    log "Stopping Windows VM"
    $DOCKER_COMPOSE -f "$CONFIG_FILE" down --volumes &>/dev/null || true
    echo -e "${GREEN}✓ VM stopped.${NC}"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}

# Restart VM
restart_lsw() {
    log "Restarting Windows VM"
    stop_lsw
    start_lsw
}


# Config suggestion
config_assistant() {
    clear
    echo -e "${CYAN}🧠 Config Assistant${NC}"
    read -p "Enter Windows version (e.g., XP, 7, 10, 11): " winversion
    winversion=$(echo "$winversion" | tr '[:upper:]' '[:lower:]')

    case "$winversion" in
        xp)
            cpu="1"
            ram="512M"
            disk="10G"
            ;;
        7|vista)
            cpu="2"
            ram="2G"
            disk="20G"
            ;;
        8|8.1|10)
            cpu="2"
            ram="4G"
            disk="64G"
            ;;
        11)
            cpu="4"
            ram="8G"
            disk="128G"
            ;;
        *)
            echo -e "${RED}Unknown version. Defaulting to Windows 11 specs.${NC}"
            winversion="11"
            cpu="4"
            ram="8G"
            disk="128G"
            ;;
    esac

    echo -e "${GREEN}Recommended specs for Windows ${winversion^}:${NC}"
    echo -e "🧠 CPU Cores: $cpu"
    echo -e "🧠 RAM Size: $ram"
    echo -e "🧠 Disk Size: $disk"

    read -p "Username [user]: " username
    username=${username:-user}

    read -s -p "Password [password]: " password
    password=${password:-password}
    echo

    cat > "$CONFIG_FILE" <<EOF
services:
  windows:
    privileged: true
    image: dockurr/windows
    container_name: lsw
    environment:
      VERSION: "$winversion"
      DISK_SIZE: "$disk"
      RAM_SIZE: "$ram"
      CPU_CORES: "$cpu"
      USERNAME: "$username"
      PASSWORD: "$password"
    ports:
      - "3389:3389"
      - "8006:8006"
    volumes:
      - ./windows:/storage
      - ./shared_storage:/data
    devices:
      - /dev/kvm
    cap_add:
      - NET_ADMIN
    restart: unless-stopped
EOF

    echo -e "${GREEN}✓ Configuration saved!${NC}"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}


# Config Wizard
config_wizard() {
    clear
    echo -e "${CYAN}Configuring LSW...${NC}"
    log "Running config wizard"

    read -p "Windows Version [11]: " winversion
    winversion=${winversion:-11}

    read -p "RAM Size (e.g., 4G) [4G]: " ram
    ram=${ram:-4G}

    read -p "CPU Cores [2]: " cpu
    cpu=${cpu:-2}

    read -p "Disk Size [32G]: " disk
    disk=${disk:-32G}

    read -p "Username [user]: " username
    username=${username:-user}

    read -s -p "Password [password]: " password
    password=${password:-password}
    echo

    cat > "$CONFIG_FILE" <<EOF
services:
  windows:
    privileged: true
    image: dockurr/windows
    container_name: lsw
    environment:
      VERSION: "$winversion"
      DISK_SIZE: "$disk"
      RAM_SIZE: "$ram"
      CPU_CORES: "$cpu"
      USERNAME: "$username"
      PASSWORD: "$password"
    ports:
      - "3389:3389"
      - "8006:8006"
    volumes:
      - ./windows:/storage
      - ./shared_storage:/data
    devices:
      - /dev/kvm
    cap_add:
      - NET_ADMIN
    restart: unless-stopped
EOF

    echo -e "${GREEN}✓ Configuration saved!${NC}"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}

# View container status
status_lsw() {
    log "Checking container status"
    echo -e "${CYAN}Container Status:${NC}"
    docker ps --filter "name=lsw" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}

# View logs
view_logs() {
    log "Viewing logs"
    echo -e "${CYAN}Recent Logs:${NC}"
    tail -n 50 "$LOG_FILE"
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read
}

# Main menu
main_menu() {
    while true; do
        clear
        echo -e "${CYAN}"
        echo "                                                           ╔══════════════════════════════════════════════╗"
        echo "                                                           ║              LSW v5 BETA 2                   ║"
        echo "                                                           ║     Linux Subsystems for Windows CLI         ║"
        echo "                                                           ╚══════════════════════════════════════════════╝"
        echo -e "${NC}"

        options="🚀 Start\n⏹️ Stop\n🔄 Restart\n⚙️ Config Wizard\n🤖 Auto-Config\n📋 Status\n📜 View Logs\n🚪 Exit"
        choice=$(echo -e "$options" | fzf --height=10 --border --ansi --prompt="Select action: ")

        case "$choice" in
            "🚀 Start") start_lsw ;;
            "⏹️ Stop") stop_lsw ;;
            "🔄 Restart") restart_lsw ;;
            "⚙️ Config Wizard") config_wizard ;;
            "🤖 Auto-Config") config_assistant ;;
            "📋 Status") status_lsw ;;
            "📜 View Logs") view_logs ;;
            "🚪 Exit") echo -e "${GREEN}Goodbye!${NC}"; exit 0 ;;
            *) echo "Invalid option"; echo -e "${YELLOW}Press Enter to continue...${NC}"; read ;;
        esac
    done
}

# Entry point
main() {
    log "LSW CLI started"
    check_docker
    main_menu
}

main "$@"
