#!/bin/bash

# =============================================================================
# LSW Installer - Snap-Free Version
# =============================================================================

# Configuration
readonly ENGINE_VERSION="V2.1"
readonly CLI_VERSION="V5 BETA 3"
readonly SCRIPT_NAME="LSW Installer"

# Dependencies
readonly SYSTEM_DEPS=("docker.io" "curl" "wget" "fzf")

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

# =============================================================================
# Utility Functions
# =============================================================================

print_header() {
    clear
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}${SCRIPT_NAME}${NC}"
    echo -e "${BLUE}================================${NC}"
    echo -e "Engine version: ${GREEN}${ENGINE_VERSION}${NC}"
    echo -e "CLI version: ${GREEN}${CLI_VERSION}${NC}"
    echo -e "${BLUE}================================${NC}"
    echo
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root or with sudo"
        echo "Usage: sudo $0"
        exit 1
    fi
}

get_package_manager() {
    if command -v apt-get &>/dev/null; then
        echo "apt"
    elif command -v dnf &>/dev/null; then
        echo "dnf"
    elif command -v yum &>/dev/null; then
        echo "yum"
    elif command -v pacman &>/dev/null; then
        echo "pacman"
    else
        echo "unknown"
    fi
}

# =============================================================================
# Package Management
# =============================================================================

is_package_installed() {
    local package="$1"
    local pkg_manager="$2"
    
    case "$pkg_manager" in
        apt) dpkg -s "$package" &>/dev/null ;;
        dnf|yum) rpm -q "$package" &>/dev/null ;;
        pacman) pacman -Qi "$package" &>/dev/null ;;
        *) return 1 ;;
    esac
}

install_system_package() {
    local package="$1"
    local pkg_manager="$2"
    
    log_info "Installing $package..."
    
    case "$pkg_manager" in
        apt) apt-get update -qq && apt-get install -y "$package" ;;
        dnf) dnf install -y "$package" ;;
        yum) yum install -y "$package" ;;
        pacman) pacman -Sy --noconfirm "$package" ;;
        *) log_error "Unsupported package manager. Please install $package manually."; return 1 ;;
    esac
}

install_system_dependencies() {
    local pkg_manager
    pkg_manager=$(get_package_manager)
    
    if [[ "$pkg_manager" == "unknown" ]]; then
        log_error "No supported package manager found"
        log_error "Please install the following packages manually: ${SYSTEM_DEPS[*]}"
        return 1
    fi
    
    log_info "Detected package manager: $pkg_manager"
    echo
    
    for package in "${SYSTEM_DEPS[@]}"; do
        if is_package_installed "$package" "$pkg_manager"; then
            log_success "$package is already installed"
        else
            if install_system_package "$package" "$pkg_manager"; then
                log_success "Successfully installed $package"
            else
                log_error "Failed to install $package"
                return 1
            fi
        fi
    done
    
    return 0
}

setup_docker_permissions() {
    log_info "Setting up Docker permissions..."
    
    if [[ -n "$SUDO_USER" ]]; then
        usermod -aG docker "$SUDO_USER"
        log_success "Added $SUDO_USER to docker group"
    else
        log_warning "Could not determine user to add to docker group"
    fi
}

finalize_installation() {
    print_header
    log_success "Installation completed successfully!"
    echo
    log_info "Note: You may need to log out and log back in for Docker permissions to take effect"
    echo
    
    if [[ -f "main.bash" ]]; then
        log_info "Making main.bash executable..."
        chmod +x main.bash
        
        echo -e "${YELLOW}Press any key to start LSW...${NC}"
        read -n 1 -s
        
        log_info "Starting LSW..."
        exec sudo -u "${SUDO_USER:-$USER}" ./main.bash
    else
        log_error "main.bash not found in current directory"
        log_info "Installation complete. You can now run your LSW application."
    fi
}

# =============================================================================
# Main Execution
# =============================================================================

main() {
    print_header
    check_root
    
    log_info "Starting LSW installation process..."
    echo
    
    log_info "Installing system dependencies..."
    if ! install_system_dependencies; then
        log_error "Failed to install system dependencies"
        exit 1
    fi
    echo
    
    setup_docker_permissions
    echo
    
    finalize_installation
}

main "$@"
