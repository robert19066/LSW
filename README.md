# Linux Subsystems for Windows (LSW) v4.2

**V5 BETA 2 is in the releases page!**
**All betas since v5 beta 2 will get in the `betas` branch!**

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Docker](https://img.shields.io/badge/Docker-Required-blue.svg)](https://docker.com)

**LSW** is a powerful Docker-based solution for running Windows virtual machines on Linux systems. It provides an intuitive command-line interface for deploying, managing, and accessing Windows environments with full GUI support through web browsers or RDP connections.

## ✨ Features

- 🖥️ **Multiple Windows Versions**: Support for Windows 11, 10, 8 Enterprise, 7 Ultimate, Vista Ultimate, and XP
- 🌐 **Web-based Access**: Full GUI access through your web browser (VNC via noVNC)
- 🖱️ **RDP Support**: Native Remote Desktop Protocol connectivity
- ⚙️ **Easy Configuration**: Interactive wizard for quick setup
- 🎨 **Enhanced CLI**: Colorized interface with intuitive menu system
- 📊 **Resource Management**: Configurable RAM, CPU, and disk allocation
- 🔧 **Container Management**: Start, stop, restart, and monitor Windows VMs
- 📋 **Logging**: Comprehensive logging and status monitoring
- 🌍 **Localization**: Multi-language and keyboard layout support

## 🚀 Quick Start

### Prerequisites
- Linux system (Ubuntu, Debian, Fedora, Arch Linux, etc.)
- Docker and Docker Compose
- At least 4GB RAM (8GB+ recommended)
- 20GB+ free disk space

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/robert19066/lsw.git
   cd lsw
   ```

2. **Run the installer:**
   ```bash
   sudo bash install.bash
   ```
   This will automatically install Docker and other dependencies.

3. **Launch LSW:**
   ```bash
   ./main.sh
   ```

### First-Time Setup

1. Select option `4` (Configure LSW) from the main menu
2. Follow the configuration wizard to set up your Windows VM:
   - Choose Windows version (11, 10, 8e, 7u, vu, xp)
   - Configure system resources (RAM, CPU, disk)
   - Set username and password
   - Select language and region settings
3. Start your Windows VM with option `1`

## 📋 Usage

### Command Line Options

```bash
./main.sh [command]
```


### Interactive Menu

Run `./main.sh` without arguments to access the interactive menu:

```
╔══════════════════════════════════════════════╗
║              LSW v4.5 Enhanced               ║
║        Linux Subsystems for Windows          ║
║            Docker-based VM Solution          ║
╚══════════════════════════════════════════════╝

Main Menu:
  1) 🚀 Start Windows VM
  2) ⏹️  Stop Windows VM
  3) 🔄 Restart Windows VM
  4) ⚙️  Configure LSW
  5) ✏️  Edit Configuration
  6) 📋 View Logs
  7) ℹ️  System Information
  8) ❓ Help
  9) 🚪 Exit
```

### Access Methods

Once your Windows VM is running, you can access it via:

1. **Web Interface** (Recommended):
   - Open http://localhost:8006 in your browser
   - Full GUI with mouse and keyboard support
   - No additional software required

2. **RDP Connection**:
   - Connect to `localhost:3389`
   - Use any RDP client (rdesktop, xfreerdp, Windows Remote Desktop)
   - Login with your configured credentials

## ⚙️ Configuration

### Configuration File Structure

LSW uses a Docker Compose file (`compose.yml`) for configuration:
Also there is a default one!

```yaml
services:
    windows:
        privileged: true
        image: dockurr/windows
        container_name: windows
        environment:
            VERSION: "11"          # Windows version
            DISK_SIZE: "32G"       # Virtual disk size
            RAM_SIZE: "4G"         # Allocated RAM
            CPU_CORES: "2"         # CPU cores
            USERNAME: "user"       # Windows username
            PASSWORD: "password"   # Windows password
            LANGUAGE: "English"    # System language
            KEYBOARD: "en-US"      # Keyboard layout
            REGION: "en-US"        # System region
            MANUAL_INSTALL: "N"    # Manual installation
        ports:
            - "3389:3389"          # RDP port
            - "8006:8006"          # Web interface port
```

### Supported Windows Versions

| Version | Code | Description |
|---------|------|-------------|
| Windows 11 | `11` | Latest Windows 11 |
| Windows 10 | `10` | Windows 10 |
| Windows 8 Enterprise | `8e` | Windows 8 Enterprise (Beta) |
| Windows 7 Ultimate | `7u` | Windows 7 Ultimate |
| Windows Vista Ultimate | `vu` | Windows Vista Ultimate |
| Windows XP | `xp` | Windows XP Professional |

## 📁 Project Structure

```
lsw/
├── install.bash          # Installation script
├── main.sh              # Enhanced main CLI script
├── compose.yml          # Docker Compose configuration
├── README.md           # This file
├── windows/            # VM storage directory (created automatically)
└── lsw.log            # Application logs
```

## 🔧 Advanced Usage

### Custom Configuration

Edit the configuration manually:
```bash
./main.sh config
# or
nano compose.yml
```

### Resource Recommendations

| Windows Version | Min RAM | Recommended RAM | Min Disk |
|----------------|---------|-----------------|----------|
| Windows 11 | 4GB | 8GB+ | 64GB |
| Windows 10 | 2GB | 4GB+ | 32GB |
| Windows 8e | 2GB | 4GB+ | 25GB |
| Windows 7u | 1GB | 2GB+ | 20GB |
| Windows Vista | 1GB | 2GB+ | 15GB |
| Windows XP | 512MB | 1GB+ | 10GB |

### Performance Optimization

1. **Enable KVM** (if available):
   - Ensure `/dev/kvm` is accessible
   - Add your user to the `kvm` group: `sudo usermod -aG kvm $USER`

2. **Allocate sufficient resources**:
   - Use at least 4GB RAM for modern Windows versions
   - Allocate multiple CPU cores for better performance

3. **Storage considerations**:
   - Use SSD storage for better I/O performance
   - Ensure adequate free space for Windows updates

## 🐳 Docker Integration

LSW leverages the [dockurr/windows](https://github.com/dockurr/windows) Docker image, which provides:

- Hardware-accelerated virtualization
- Automatic Windows installation
- VNC and RDP server setup
- Persistent storage management
- Network configuration

## 🔍 Troubleshooting

### Common Issues

**Docker permission denied:**
```bash
sudo usermod -aG docker $USER
newgrp docker
```

**VM won't start:**
- Check Docker daemon is running: `sudo systemctl status docker`
- Verify adequate system resources
- Check logs: `./main.sh logs`

**Slow performance:**
- Increase allocated RAM and CPU cores
- Ensure KVM is enabled and accessible
- Close unnecessary applications on host system

**Can't access web interface:**
- Verify port 8006 is not blocked by firewall
- Check if another service is using port 8006: `netstat -tlnp | grep 8006`
- Wait for Windows to fully boot (can take 5-10 minutes)

**RDP connection fails:**
- Ensure port 3389 is available
- Check Windows is fully booted
- Verify username/password are correct

### Log Analysis

View detailed logs:
```bash
./main.sh logs
# or
docker logs windows
```

Check LSW application logs:
```bash
tail -f lsw.log
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the GNU General Public License v3.0 (GPLv3).

You are free to use, modify, and distribute this software, provided that any derivative works are also distributed under the same license. Commercial use is permitted, but you must keep the source code open and attribute the original author.

See the full license text at: https://www.gnu.org/licenses/gpl-3.0.html

## To note 📋

- The commit and release notations are different,its just me being messy.
- Only major releases will be published.

## Development path:
- v5: More versions and customisation! Name change from LSW to USW(Unix Subsystems for Windows,since it can run on MacOS)
- v5.5 We will introduce a possible MSE(Mac For Everyone) for Windows and Linux!
- v6: MSE,USW will be merged into an VM software named VMLandia



## 🙏 Special Thanks to:

- [dockurr/windows](https://github.com/dockurr/windows) - Docker Windows container
- Docker community for containerization technology
- All contributors and users of LSW

## 📧 Author

**robert19066**

---

⭐ If you find LSW useful, please consider giving it a star!
