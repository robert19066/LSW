#!/bin/bash

# LSW (Linux Subsystems for Windows) - Enhanced CLI
# Version 4.1 - Improved interface and functionality

set -euo pipefail
chmod +x ./firefox.sh

# Colors for better UI
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Configuration
CONFIG_FILE="./compose.yml"
LOG_FILE="./lsw.log"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Print colored text
print_color() {
    local color=$1
    local text=$2
    echo -e "${color}${text}${NC}"
}

# Print banner
print_banner() {
    clear
    print_color "$CYAN" "╔══════════════════════════════════════════════╗"
    print_color "$CYAN" "║                  LSW v4.5                    ║"
    print_color "$CYAN" "║          Linux Subsystems for Windows        ║"
    print_color "$CYAN" "║            Docker-based VM Solution          ║"
    print_color "$CYAN" "╚══════════════════════════════════════════════╝"
    echo
}

# Check if Docker is running
check_docker() {
    if ! docker info &>/dev/null; then
        print_color "$RED" "[!] Docker is not running or not accessible."
        print_color "$YELLOW" "[*] Please start Docker and ensure your user is in the docker group."
        exit 1
    fi
}

# Check if config exists
check_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_color "$YELLOW" "[!] No configuration file found."
        print_color "$BLUE" "[*] Please run configuration first."
        return 1
    fi
    return 0
}

# Get container status
get_container_status() {
    if docker ps -q -f name=windows &>/dev/null; then
        if docker ps -q -f name=windows | grep -q .; then
            echo "running"
        else
            echo "stopped"
        fi
    else
        echo "not_created"
    fi
}

# Show container info
show_status() {
    local status=$(get_container_status)
    echo
    print_color "$WHITE" "Container Status:"
    case $status in
        "running")
            print_color "$GREEN" "  ✓ Windows VM is running"
            print_color "$BLUE" "  📡 Web interface: http://localhost:8006"
            print_color "$BLUE" "  🖥️  RDP connection: localhost:3389"
            ;;
        "stopped")
            print_color "$YELLOW" "  ⏸️  Windows VM is stopped"
            ;;
        "not_created")
            print_color "$RED" "  ❌ Windows VM container not created"
            ;;
    esac
    echo
}

# Start LSW
start_lsw() {
    print_color "$BLUE" "[*] Starting Windows VM..."
    log "Starting LSW container"
    
    # Clean up any existing containers
    docker-compose -f "$CONFIG_FILE" down --volumes &>/dev/null || true
    
    print_color "$GREEN" "[+] Opening web interface at http://localhost:8006"
    print_color "$GREEN" "[+] RDP available on localhost:3389"
    print_color "$YELLOW" "[*] Tip: It may take a few minutes for Windows to fully boot"
    
    # Start the container
    docker-compose -f "$CONFIG_FILE" up
}

# Stop LSW
stop_lsw() {
    print_color "$YELLOW" "[*] Stopping Windows VM..."
    docker-compose -f "$CONFIG_FILE" down --volumes
    print_color "$GREEN" "[+] Windows VM stopped successfully"
    log "Stopped LSW container"
}

# Restart LSW
restart_lsw() {
    print_color "$YELLOW" "[*] Restarting Windows VM..."
    stop_lsw
    sleep 2
    start_lsw
}

# View logs
view_logs() {
    clear
    print_color "$CYAN" "=== LSW Container Logs ==="
    echo
    if docker ps -a -q -f name=windows | grep -q .; then
        docker logs windows --tail 50 -f
    else
        print_color "$RED" "[!] No Windows container found"
    fi
}

# Configuration wizard
config_wizard() {
    clear
    print_color "$CYAN" "╔══════════════════════════════════════════════╗"
    print_color "$CYAN" "║            Configuration Wizard              ║"
    print_color "$CYAN" "╚══════════════════════════════════════════════╝"
    echo
    
    # Windows Version
    print_color "$WHITE" "Available Windows versions:"
    print_color "$GREEN" "  • 11  - Windows 11 (Latest)"
    print_color "$GREEN" "  • 10  - Windows 10"
    print_color "$GREEN" "  • 8e  - Windows 8 Enterprise (BETA)"
    print_color "$GREEN" "  • 7u  - Windows 7 Ultimate"
    print_color "$GREEN" "  • vu  - Windows Vista Ultimate"
    print_color "$GREEN" "  • xp  - Windows XP"
    echo
    read -p "Enter Windows version [default: 11]: " winversion
    winversion=${winversion:-11}
    
    case "$winversion" in
        11|10|8e|7u|vu|xp)
            print_color "$GREEN" "[+] Selected Windows $winversion"
            ;;
        *)
            print_color "$RED" "[!] Invalid version. Using Windows 11."
            winversion="11"
            ;;
    esac
    
    # System Resources
    echo
    print_color "$WHITE" "System Resources Configuration:"
    read -p "Disk size (e.g., 20G, 50G) [default: 32G]: " disk_size
    disk_size=${disk_size:-32G}
    
    read -p "RAM size (e.g., 4G, 8G) [default: 4G]: " ram_size
    ram_size=${ram_size:-4G}
    
    read -p "CPU cores (e.g., 2, 4) [default: 2]: " cpu_cores
    cpu_cores=${cpu_cores:-2}
    
    # User Configuration
    echo
    print_color "$WHITE" "User Configuration:"
    read -p "Username [default: user]: " username
    username=${username:-user}
    
    read -s -p "Password [default: password]: " password
    password=${password:-password}
    echo
    
    # Localization
    echo
    print_color "$WHITE" "Localization Settings:"
    read -p "Language (e.g., English, Spanish) [default: English]: " language
    language=${language:-English}
    
    read -p "Keyboard layout (e.g., en-US, es-ES) [default: en-US]: " keyboard_layout
    keyboard_layout=${keyboard_layout:-en-US}
    
    read -p "Region (e.g., en-US, es-ES) [default: en-US]: " region
    region=${region:-en-US}
    
    # Manual Installation
    echo
    read -p "Manual installation? (Y/N) [default: N]: " manual_install
    manual_install=${manual_install:-N}
    
    # Generate configuration
    print_color "$BLUE" "[*] Generating configuration file..."
    cat <<EOF > "$CONFIG_FILE"
services:
    windows:
        privileged: true
        image: dockurr/windows
        container_name: windows
        environment:
            VERSION: "$winversion"
            DISK_SIZE: "$disk_size"
            RAM_SIZE: "$ram_size"
            CPU_CORES: "$cpu_cores"
            USERNAME: "$username"
            PASSWORD: "$password"
            LANGUAGE: "$language"
            KEYBOARD: "$keyboard_layout"
            REGION: "$region"
            MANUAL_INSTALL: "$manual_install"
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
    
    print_color "$GREEN" "[+] Configuration saved successfully!"
    log "Configuration created with Windows $winversion, RAM: $ram_size, CPU: $cpu_cores"
    
    echo
    read -p "Start Windows VM now? (Y/N) [default: Y]: " start_now
    if [[ "${start_now:-Y}" =~ ^[Yy]$ ]]; then
        start_lsw
    fi
}

# Edit configuration manually
edit_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_color "$RED" "[!] No configuration file found. Run wizard first."
        return 1
    fi
    
    print_color "$BLUE" "[*] Opening configuration file..."
    
    # Try different editors
    if command -v nano &>/dev/null; then
        nano "$CONFIG_FILE"
    elif command -v vim &>/dev/null; then
        vim "$CONFIG_FILE"
    elif command -v vi &>/dev/null; then
        vi "$CONFIG_FILE"
    else
        print_color "$RED" "[!] No text editor found. Please install nano, vim, or vi."
        return 1
    fi
    
    print_color "$GREEN" "[+] Configuration updated."
}

# System information
show_system_info() {
    clear
    print_color "$CYAN" "=== System Information ==="
    echo
    
    print_color "$WHITE" "Docker Status:"
    if command -v docker &>/dev/null; then
        if docker info &>/dev/null; then
            print_color "$GREEN" "  ✓ Docker is running"
            print_color "$BLUE" "  Version: $(docker --version)"
        else
            print_color "$RED" "  ❌ Docker is not running"
        fi
    else
        print_color "$RED" "  ❌ Docker is not installed"
    fi
    
    echo
    print_color "$WHITE" "System Resources:"
    print_color "$BLUE" "  CPU: $(nproc) cores"
    print_color "$BLUE" "  RAM: $(free -h | awk '/^Mem:/ {print $2}')"
    print_color "$BLUE" "  Disk: $(df -h . | awk 'NR==2 {print $4 " available"}')"
    
    echo
    print_color "$WHITE" "LSW Configuration:"
    print_color "$BLUE" "  LSW Version: 4.6 (Stable)" 
    print_color "$BLUE" "Engine Version: 2"
    if [[ -f "$CONFIG_FILE" ]]; then
        print_color "$GREEN" "  ✓ Configuration file exists"
        local version=$(grep "VERSION:" "$CONFIG_FILE" | cut -d'"' -f2)
        local ram=$(grep "RAM_SIZE:" "$CONFIG_FILE" | cut -d'"' -f2)
        local cpu=$(grep "CPU_CORES:" "$CONFIG_FILE" | cut -d'"' -f2)
        print_color "$BLUE" "  Windows Version: $version"
        print_color "$BLUE" "  Allocated RAM: $ram"
        print_color "$BLUE" "  Allocated CPU: $cpu cores"
    else
        print_color "$RED" "  ❌ No configuration file found"
    fi
    
    echo
    show_status
    
    read -p "Press Enter to continue..."
}

# Help menu
show_help() {
    clear
    print_color "$CYAN" "=== LSW Help ==="
    echo
    print_color "$WHITE" "LSW (Linux Subsystems for Windows) allows you to run Windows VMs"
    print_color "$WHITE" "using Docker containers with full GUI support."
    echo
    print_color "$YELLOW" "Quick Start:"
    print_color "$BLUE" "  1. Configure LSW with the wizard"
    print_color "$BLUE" "  2. Start the Windows VM"
    print_color "$BLUE" "  3. Access via web browser (http://localhost:8006)"
    print_color "$BLUE" "  4. Or connect via RDP (localhost:3389)"
    echo
    print_color "$YELLOW" "Access Methods:"
    print_color "$GREEN" "  Web Interface: http://localhost:8006"
    print_color "$GREEN" "  RDP Connection: localhost:3389"
    print_color "$GREEN" "  Username/Password: As configured"
    echo
    print_color "$YELLOW" "Troubleshooting:"
    print_color "$BLUE" "  • Ensure Docker is running and accessible"
    print_color "$BLUE" "  • Check container logs for errors"
    print_color "$BLUE" "  • Verify your user is in the docker group"
    print_color "$BLUE" "  • Allow a few minutes for Windows to boot"
    echo
    read -p "Press Enter to continue..."
}

# Main menu
main_menu() {
    while true; do
        print_banner
        show_status
        
        print_color "$WHITE" "Main Menu:"
        echo "  1) 🚀 Start Windows VM"
        echo "  2) ⏹️  Stop Windows VM"
        echo "  3) 🔄 Restart Windows VM"
        echo "  4) ⚙️  Configure LSW"
        echo "  5) ✏️  Edit Configuration"
        echo "  6) 📋 View Logs"
        echo "  7) ℹ️  System Information"
        echo "  8) ❓ Help"
        echo "  9) 🚪 Exit"
        echo
        
        read -p "$(print_color "$CYAN" "Enter your choice [1-9]: ")" choice
        
        case "$choice" in
            1)
                if check_config; then
                    start_lsw
                else
                    echo
                    read -p "Run configuration wizard? (Y/N): " run_wizard
                    if [[ "$run_wizard" =~ ^[Yy]$ ]]; then
                        config_wizard
                    fi
                fi
                ;;
            2)
                stop_lsw
                read -p "Press Enter to continue..."
                ;;
            3)
                if check_config; then
                    restart_lsw
                else
                    print_color "$RED" "[!] No configuration found. Please configure first."
                    read -p "Press Enter to continue..."
                fi
                ;;
            4)
                config_wizard
                ;;
            5)
                edit_config
                ;;
            6)
                view_logs
                ;;
            7)
                show_system_info
                ;;
            8)
                show_help
                ;;
            9)
                print_color "$GREEN" "[+] Thank you for using LSW!"
                log "LSW session ended"
                exit 0
                ;;
            *)
                print_color "$RED" "[!] Invalid choice. Please select 1-9."
                read -p "Press Enter to continue..."
                ;;
        esac
    done
}

# Main execution
main() {
    # Initialize log
    log "LSW v4.1 started"
    
    # Check Docker availability
    check_docker
    
    # Handle command line arguments
    case "${1:-}" in
        "start"|"up")
            if check_config; then
                start_lsw
            else
                print_color "$RED" "[!] No configuration found. Please run the configuration wizard first."
                exit 1
            fi
            ;;
        "stop"|"down")
            stop_lsw
            ;;
        "restart")
            if check_config; then
                restart_lsw
            else
                print_color "$RED" "[!] No configuration found."
                exit 1
            fi
            ;;
        "config")
            config_wizard
            ;;
        "status")
            print_banner
            show_status
            ;;
        "logs")
            view_logs
            ;;
        "help"|"-h"|"--help")
            show_help
            ;;
        "")
            main_menu
            ;;
        *)
            print_color "$RED" "[!] Unknown command: $1"
            print_color "$BLUE" "Available commands: start, stop, restart, config, status, logs, help"
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"