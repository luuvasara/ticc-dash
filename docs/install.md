<!-- Recovered from https://web.archive.org/web/20260501031714id_/https://ticc-dash.org/install.html on 2026-12-13 -->

# Installation

## Install TICC-DASH on your system

The command below downloads and runs the official installer from the GitHub repository. This installer sets up TICC-DASH under `/opt/ticc-dash`, creates a Python virtual environment, installs all dependencies, adds a sudoers rule for `chronyc`, creates and enables the `systemd` service, and starts the dashboard on boot.

1. Run the TICC-DASH installer:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/luuvasara/ticc-dash/main/install_ticc_dash.sh | bash
   ```

2. After installation, open the dashboard at:

   ```
   http://<your-server-ip>:5000/
   ```

## Upgrade from the old version (_Chrony NTP Web Interface V2_)

1. Stop & remove the old service:

   ```bash
   sudo systemctl stop chronyweb.service
   sudo systemctl disable chronyweb.service
   sudo rm /etc/systemd/system/chronyweb.service
   sudo rm -rf ~/chrony_web
   ```

2. Run the TICC-DASH installer:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/luuvasara/ticc-dash/main/install_ticc_dash.sh | bash
   ```

3. After installation, open the dashboard at:

   ```
   http://<your-server-ip>:5000/
   ```

### Requirements

- Debian/Ubuntu Linux (Support for other Distro's are in progress)
- Python 3.10+
- Chrony already installed and running as server
- `sudo` for `/usr/bin/chronyc` (granted by the installer)

### Install path & structure

```
/opt/ticc-dash
├── ticc-dash.py
├── venv/
└── static/
    ├── img/
    │   └── ticc-dash-logo.png
    └── vendor/
```

systemd unit: `/etc/systemd/system/ticc-dash.service`  
sudoers: `/etc/sudoers.d/ticc-dash`
