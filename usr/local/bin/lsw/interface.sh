LSW_DIR="/usr/local/bin/lsw"

main_menu() {
  echo -e "${CYAN}========== LSW V.3 STABILE INTERFACE ==========${NC}"
  echo -e "${YELLOW}1.${NC} Boot LSW"
  echo -e "${YELLOW}2.${NC} Install .exe file to LSW (requires path)"
  echo -e "${YELLOW}3.${NC} Install a package using winetricks"
  echo -e "${YELLOW}4.${NC} Quit"
  echo
  read -rp "Select an option [1-4]: " choice

  case $choice in
    1)
      if [ -f "$LSW_DIR/main.sh" ]; then
        chmod +x "$LSW_DIR/main.sh"
        echo -e "${GREEN}Launching LSW...${NC}"
        "$LSW_DIR/main.sh"
      else
        echo -e "${RED}main.sh not found in $LSW_DIR.${NC}"
      fi
      ;;
    2)
      read -rp "Enter the full path to the .exe file: " exe_path
      if [ -f "$exe_path" ]; then
        winetricks --force "$exe_path"
      else
        echo -e "${RED}File not found: $exe_path${NC}"
      fi
      ;;
    3)
      read -rp "Enter the name of the Winetricks package to install: " pkg
      if [[ -n "$pkg" ]]; then
        winetricks -q "$pkg"
      else
        echo -e "${RED}No package name provided.${NC}"
      fi
      ;;
    4)
      echo -e "${GREEN}Goodbye!${NC}"
      exit 0
      ;;
    *)
      echo -e "${RED}Invalid option. Try again.${NC}"
      ;;
  esac

  echo
  read -rp "Press [Enter] to return to the menu..."
  main_menu
}

main_menu
