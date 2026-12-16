# TICC-DASH

<p align="center">
  <img width="500" height="500" alt="ticc-dash-logo-dark-without-background" src="https://github.com/user-attachments/assets/35b6d438-60da-485b-a0d4-c01708e4b059" />
</p>

<h1 align="center">TICC-DASH</h1>
<p align="center"><em>Time Information of Chrony Clients - Dashboard</em></p>

<p align="center">
  <a href="docs/index.md"><img src="https://img.shields.io/badge/docs-in%20this%20repo-0ea5a5?style=flat-square"/></a>
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/version-2026.12.16b-blue?style=flat-square"/></a>
  <img src="https://img.shields.io/badge/python-3.10%2B-green?style=flat-square"/>
  <img src="https://img.shields.io/badge/license-MIT-yellow?style=flat-square"/>
</p>

A sleek, live‑updating web interface to monitor your **Chrony NTP clients**. Built with Python (Flask) · Bootstrap 5 · Vanilla JS + AJAX (jQuery) · Chrony/chronyc · systemd

**Formerly known as Chrony NTP Web Interface (V2) - now improved and rebranded as TICC-DASH.** 

**Credits:** Originally created by [anoniemerd](https://github.com/anoniemerd), with container support contributed by
[Venthe](https://github.com/venthe) ([#9](https://github.com/luuvasara/ticc-dash/pull/9)). Now maintained by
[luuvasara](https://github.com/luuvasara); the repository moved here in December 2026. Questions about the app or the
container image go to the [issues](https://github.com/luuvasara/ticc-dash/issues). Changes are listed in
[CHANGELOG.md](CHANGELOG.md).

**Background:** TICC-DASH grew out of anoniemerd's Chrony NTP Web Interface, written because checking which clients use
an NTP server meant opening an SSH session and running chronyc every time. Version 2 was announced on
[r/selfhosted on 2025-08-16](https://www.reddit.com/r/selfhosted/comments/1mrrj0i/chrony_ntp_web_interface_v2/)
([archived copy](https://web.archive.org/web/20250818020714/https://www.reddit.com/r/selfhosted/comments/1mrrj0i/chrony_ntp_web_interface_v2/)).
---

## 🔗 Quick links

- 🌐 **Documentation:** [docs/](docs/index.md)
- 📥 **Install guide:** [docs/install.md](docs/install.md)
- 🗑️ **Uninstall guide:** [docs/uninstall.md](docs/uninstall.md)
- 📚 **Docs (how it works, service commands):** [docs/docs.md](docs/docs.md)
- 🖼️ **Screenshots:** [docs/screenshots.md](docs/screenshots.md)
- ℹ️ **About & background:** [docs/about.md](docs/about.md)

---

## ✨ What’s new vs. the old version

- 🎯 **New brand & visuals** - fresh logo, modern typography & improved layout.
- 🧭 **Centered header** - logo and title perfectly aligned and responsive.
- 🟢 **Improved status indicators** - compact OK / Warning / Critical badges.
- 🌓 **Dynamic light/dark themes** with theme persistence.
- 🔎 **Real‑time search, sorting, and client statistics**.
- 🔄 **Expandable client rows** for detailed metrics.
- 💾 **Local storage** remembers your theme and expanded rows.
- 🧩 **More robust `chronyc` parsing** for hostnames, IPv4, and IPv6.
- 🧱 **Production‑grade installation** using `systemd` & `bash`.
- 📦 **Logical system path:** `/opt/ticc-dash` instead of a user’s home folder.
- ⚙️ **Automatic systemd setup** with start‑on‑boot and journald logging.
- 🚀 **One‑line install & uninstall scripts**.

---


## 📷 Screenshots

<img width="1910" height="976" alt="ticc-dash1" src="https://github.com/user-attachments/assets/aa6b70ad-9c64-4914-8f49-020a40c583ef" />

<img width="1912" height="975" alt="ticc-dash4" src="https://github.com/user-attachments/assets/8b25e76c-b0f0-458c-95c8-83d77eda3639" />


> For more screenshots, see the screenshots page: [docs/screenshots.md](docs/screenshots.md).

---

## 🚀 Quick Install

Installs into `/opt/ticc-dash` and runs automatically as a system service:

```bash
curl -fsSL https://raw.githubusercontent.com/luuvasara/ticc-dash/main/install_ticc_dash.sh | bash
```

Then open the dashboard at:

```
http://<your-server-ip>:5000/
```

> For more information see [docs/install.md](docs/install.md).

### 🧹 Uninstall

Clean removal (service, files, and sudoers entry):

```bash
curl -fsSL https://raw.githubusercontent.com/luuvasara/ticc-dash/main/uninstall_ticc_dash.sh | bash
```

Full uninstall notes: [docs/uninstall.md](docs/uninstall.md).

---

## 🧠 How it works

- Runs `chronyc clients` via `sudo` to collect live NTP client data (directly when the service runs as root).
  With sudo (sudo.ws) the sudoers rule sets `!log_allowed, !pam_session` for `chronyc` only, so the
  once-a-second poll doesn't write three log lines per call to the journal. sudo-rs, the default sudo on
  Ubuntu 26.04, has no such settings: there the installer writes the rule without them, and each call is logged.
- Parses and groups hostnames, IPv4 and IPv6.
- Exposes two endpoints: `/` (dashboard UI) and `/data` (JSON).
- Frontend uses small AJAX calls every second for live updates.
- Sorting, filtering, and row expansion handled client‑side.

Technical deep‑dive: [docs/docs.md](docs/docs.md).

---

## ⚙️ Requirements

- Debian/Ubuntu Linux
- Python **3.10+**
- **chrony** service installed and active
- Sudo access for `/usr/bin/chronyc` (the installer configures a sudoers rule)

---

## 🧩 Installed structure

```
/opt/ticc-dash
├── ticc-dash.py
├── venv/
└── static/
    └── img/
        └── ticc-dash-logo.png
```

Systemd unit: `/etc/systemd/system/ticc-dash.service`  
Sudoers rule: `/etc/sudoers.d/ticc-dash`

---

## 🔧 Managing the service

```bash
sudo systemctl status ticc-dash.service
sudo systemctl restart ticc-dash.service
sudo journalctl -u ticc-dash.service -f
```

More commands & explanations: [docs/docs.md](docs/docs.md#manage-the-systemd-service).

---

## 🔁 Upgrading from the old version (Chrony NTP Web Interface V2)

If you used **Chrony NTP Web Interface V2**, migrate easily:

1. Stop and remove the old service
```bash
sudo systemctl stop chronyweb.service
sudo systemctl disable chronyweb.service
sudo rm /etc/systemd/system/chronyweb.service
sudo rm -rf ~/chrony_web
```

2. Run the TICC‑DASH installer
```bash
curl -fsSL https://raw.githubusercontent.com/luuvasara/ticc-dash/main/install_ticc_dash.sh | bash
```

3. Then open the dashboard at:
```
http://<your-server-ip>:5000/
```

---

## Configuration

The application can be configured using environment variables.

| Variable | Default | Description |
|---|---|---|
| `TZ` | `Etc/UTC` | Timezone used by the application. |
| `CHRONY_USE_SUDO` | `true` | Whether to execute `chronyc` through `sudo`. Set to `false` when the container user can access the Chrony command socket directly. |
| `CHRONY_SOCKET` | unset | Path to the Chrony Unix command socket. When set, `chronyc` is invoked with `-h <socket> -n`. |
| `CHRONY_RESOLVE_NAMES` | `true` | Look up client hostnames (reverse DNS, cached for an hour) and show them next to the IP address. Set to `false` to show IP addresses only. |
| `SYNC_SAMPLE_INTERVAL` | `10` | Seconds between sync-history samples (offset, RMS offset, frequency, CPU temperature, per-source offsets). |
| `SYNC_HISTORY_SECONDS` | `86400` | How much sync history to keep. History lives in memory and starts over when the service restarts. |
| `CPU_TEMP_PATH` | `/sys/class/thermal/thermal_zone0/temp` | CPU temperature source, plotted against frequency error (crystal drift follows temperature). |
| `GPSD_HOST` / `GPSD_PORT` | `127.0.0.1` / `2947` | gpsd to query for GPS fix, satellites used/visible and HDOP. Shown as "gpsd not reachable" if absent. |

### Time sync panel

Above the client list, the front page shows whether this server is actually synchronised and to what:

- 🟢 synchronised to a local reference clock (e.g. PPS), or to the network when no reference clock is configured
- 🟡 synchronised over the network although a reference clock is configured — the GPS/PPS is not being used
- 🔴 not synchronised

It also lists reference, stratum, system clock offset, RMS offset, frequency error, root dispersion, last clock update,
leap status, CPU temperature, GPS fix, every chrony source with its reach register (last 8 polls), and graphs of
offset/RMS, frequency vs CPU temperature, and per-source offsets over 15 min – 24 h. JSON is available at `/sync` and
`/sync/history?range=<seconds>`. The history sampler runs in the web process, so run gunicorn with a single worker (the default).

For example:

```bash
TZ: "Europe/Warsaw"
CHRONY_USE_SUDO: "false"
CHRONY_SOCKET: "/var/run/chrony/chronyd.sock"
```
With this configuration, the application executes:

`chronyc -h /var/run/chrony/chronyd.sock -n clients`

## Containers

The application can be run as a container using the provided `Dockerfile`:

```bash
docker build -t ticc-dash .
docker run --rm -p 5000:5000 ticc-dash
```

When running alongside a Chrony container, mount the Chrony runtime directory into the dashboard container:

`docker run --rm -v /var/run/chrony:/var/run/chrony -p 5000:5000 ticc-dash`

The mount must be writable: `chronyc` creates its own reply socket next to `chronyd.sock`, so with a read-only mount
it fails with "Read-only file system". The image expects the socket at `/var/run/chrony/chronyd.sock` (`CHRONY_SOCKET`).

The same command works with chronyd running on the host (`-v /run/chrony:/var/run/chrony`). chronyd's socket directory
is open only to chronyd's own user, so when the container starts as root it switches to the user and group that own
that directory before starting the web server, and logs which ones it uses. With `--user` it runs as the given user.

The container by default listens on port `5000`.

## 🧠 Troubleshooting

| Problem | Solution |
|--------|----------|
| ❌ No clients showing | Run `sudo chronyc clients` manually to verify |
| ⚙️ Service not starting | Check logs: `sudo journalctl -u ticc-dash.service -f` |
| 🔒 Port already in use | Free port 5000 or put a reverse proxy (e.g., Nginx) in front |
| 🧩 Missing logo | Ensure `ticc-dash-logo.png` exists under `/opt/ticc-dash/static/img/` |

More tips: [docs/docs.md](docs/docs.md#troubleshooting).

---

## 📄 License

- Documentation: [docs/](docs/index.md)

Released under the **MIT License**.  
© 2025 – TICC‑DASH Project.
