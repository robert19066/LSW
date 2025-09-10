#!/bin/bash
docker-compose -f compose.yml down --volumes
rm -rf ./windows
clear
echo "LSW V4.0"
echo "=============================="


# Main menu
echo "Select an option:"
echo "1) Start LSW"
echo "2) Configure LSW"
echo "3) Exit"
read -p "Enter your choice (1 or 2): " choice

case "$choice" in
    1)
        clear
        echo "[*] Starting LSW..."
        echo "[*] Opening web interface at http://localhost:8006"
        echo "[*] Use RDP to connect to the Windows VM on port 3389"
        echo "[*] Tip: spam the refresh button XD"
        google-chrome --no-sandbox "http://localhost:8006" &
        docker-compose -f compose.yml up

        ;;
    2)
        clear
        echo "Configuration Menu:"
        echo "1) Create a configuration file using the wizard (recommended for first-time users)"
        echo "2) Open the config file with nano"
        read -p "Enter your choice (1 or 2): " config_choice

        case "$config_choice" in
            1)
                clear
                echo "[*] Launching configuration wizard..."
                
                # Wizard scaffold begins here
                CONFIG_PATH="./compose.yml"
                mkdir -p "$(dirname "$CONFIG_PATH")"

                echo "Windows version(11, 10, 8e(BETA), 7u, vu, xp):"
                read winversion
                if [ "$winversion" == "11" ] || [ "$winversion" == "10" ] || [ "$winversion" == "8e" ] || [ "$winversion" == "7u" ] || [ "$winversion" == "vu" ] || [ "$winversion" == "xp" ]; then
                  echo "[+] Valid version"
                else
                  echo "[!] Invalid version. Please run the script again and select a valid version."
                  exit 1
                fi

                echo "Step 1 out of 9: Disk size (e.g., 20G):"
                read disk_size

                echo "Step 2 out of 9: Ram size (e.g., 4G):"
                read ram_size

                echo "Step 3 out of 9: CPU cores (e.g., 2):"
                read cpu_cores

                echo "Step 4 out of 9: Username:"
                read username

                echo "Step 5 out of 9: Password:"
                read -s password

                echo "Step 6 out of 9: Language (e.g., Arabic):"
                read language

                echo "Step 7 out of 9: Keyboard layout (e.g., en-US):"
                read keyboard_layout

                echo "Step 8 out of 9: Region (e.g., en-US):"
                read region

                echo "Final step: Manual installation? (Y/N):"
                read manual_install
                if [ "$manual_install" == "Y" ]; then
                    echo "[+] Manual installation selected"
                else
                    echo "[+] Automatic installation selected"
                fi
                
                echo "[*] Generating configuration file..."
                # Create basic Docker Compose YAML
                cat <<EOF | sudo tee "$CONFIG_PATH" > /dev/null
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
EOF

                echo "[+] Configuration saved to $CONFIG_PATH"
                ;;
            2)
                clear
                echo "[*] Opening config file in nano..."
                sudo nano /etc/lsw/compose.yml
                ;;
            *)
                echo "[!] Invalid choice. Please run the script again and select either 1 or 2."
                exit 1
                ;;
        esac
        ;;
    3)
        echo "[*] Exiting..."
        exit 0
        ;;
    *)
        echo "[!] Invalid choice. Please run the script again and select either 1, 2, or 3."
        exit 1
        ;;
esac
