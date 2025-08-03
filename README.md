# Linux Subsystems for Windows (LSW)

**THIS IS AN PRIVATE REPOSITORY ONLY FOR WORKING,THIS REPOSITORY WILL BE PUBLIC**

LSW is a shell-based utility for running Windows subsystems (PowerShell, CMD, and more in the future) on Linux using Wine and Winetricks. It provides a simple interface for launching shells, installing Windows executables, and managing packages via Winetricks.

## Features
- Launch PowerShell and CMD via Wine
- Install Windows .exe files
- Install packages using Winetricks
- Interactive menu-driven interface
- Colorful output and user-friendly prompts

## Project Structure
```
DEBIAN/
  control                # (Debian packaging control file)
usr/
  local/
    bin/
      lsw/
        install.sh       # Installation script for LSW and dependencies
        interface.sh     # Main interactive menu for LSW features
        main.sh          # Shell launcher for PowerShell/CMD via Wine
        test_interface.sh# (To be used for testing interface.sh)
```

## Installation
Run the installer script as root to set up LSW and its dependencies:

```bash
sudo bash /usr/local/bin/lsw/install.sh
```

- Installs Wine, Winetricks, Figlet
- Configures Wine environment with required components
- Launches the LSW interface after installation

## Usage
After installation, you can launch the interface directly:

```bash
/usr/local/bin/lsw/interface.sh
```

### Interface Options
1. **Boot LSW**: Launches the main shell selection menu (PowerShell/CMD)
2. **Install .exe file**: Installs a Windows executable using Winetricks
3. **Install a package**: Installs a Winetricks package
4. **Quit**: Exits the interface

## Scripts Overview
- **install.sh**: Handles installation, dependency setup, and launches the interface
- **interface.sh**: Provides the main menu for LSW operations
- **main.sh**: Lets you choose and launch PowerShell or CMD via Wine
- **test_interface.sh**: (For future use) Script for testing interface.sh functionality

## Requirements
There are NO requirements,as the installer configures and installs all dependencies.

## Notes
- The installer detects your package manager (apt, dnf, pacman)
- All scripts use colorized output for clarity
- For issues, check `/tmp/lsw_spinner.log` after installation

## License
This project is licensed under the GNU General Public License v3.0 (GPLv3).

You are free to use, modify, and distribute this software, provided that any derivative works are also distributed under the same license. Commercial use is permitted, but you must keep the source code open and attribute the original author.

See the full license text at: https://www.gnu.org/licenses/gpl-3.0.html

## Author
robert19066
