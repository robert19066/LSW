#!/bin/bash

# Colors
NC='\033[0m'       # No Color
CYAN='\033[0;36m'
GREEN='\033[0;32m'
# Define the ANSI escape code for the color red and assign it to the variable RED.
RED='\033[0;31m'
YELLOW='\033[1;33m'

# Banner
clear
figlet "LSW V0.3" 2>/dev/null || echo "LSW V0.3"
echo -e "${CYAN}Welcome to Linux Subsystems for Windows${NC}"
echo

# Trap Ctrl+C to exit cleanly
trap 'echo -e "\n${YELLOW}Exiting... Goodbye!${NC}"; exit 0' SIGINT

while true; do
    echo -e "${YELLOW}Select the shell to launch:${NC}"
    echo -e "  1) PowerShell"
    echo -e "  2) CMD"
    echo -e "  3) Quit"
    echo

    read -rp "Enter your choice (1-3): " choice
    echo

    case "$choice" in
        1)
            echo -e "${GREEN}Launching PowerShell via Wine...${NC}"
            wine powershell.exe 2>/dev/null
            ;;
        2)
            echo -e "${GREEN}Launching CMD via Wine...${NC}"
            wine cmd.exe 2>/dev/null
            ;;
        3)
            echo -e "${CYAN}Thanks for using LSW. Goodbye!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice. Please enter 1, 2, or 3.${NC}"
            echo
            ;;
    esac

    echo
done
