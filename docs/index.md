<!-- Recovered from https://web.archive.org/web/20260501031712id_/https://ticc-dash.org/ on 2026-12-13 -->
<!-- Images (original URLs, not in repo static/img): https://ticc-dash.org/assets/img/ticc-dash-hero.png (alt: TICC-DASH Hero Logo; Wayback: https://web.archive.org/web/20260501031712im_/https://ticc-dash.org/assets/img/ticc-dash-hero.png) -->

# Monitor your Chrony Clients in Real-Time

TICC-DASH - Time Information of Chrony Clients Dashboard

[Install Now](install.md) [Learn More](docs.md)

Built with Python (Flask) · Bootstrap 5 · Vanilla JS + AJAX (jQuery) · Chrony/chronyc · systemd

Formerly known as **Chrony NTP Web Interface (V2)** - now improved and rebranded as **TICC-DASH**.

## 🕙 TICC-DASH core functions

- 📊 Live dashboard for Chrony NTP clients (clean UI, responsive layout)
- ⚡ One-line install & uninstall scripts from the official repository
- 🌓 Dynamic light/dark themes with persistence (saved in localStorage)
- 🔎 Real-time search, sorting, and client statistics
- 📂 Expandable client rows with detailed metrics (NTP, Drop, Cmd, Interval, Last)
- 🧠 Robust parsing and sorting of hostnames, IPv4 and IPv6 addresses
- 🔗 JSON API at `/data` for integrations and tooling
- ⚙️ Runs as a systemd service on port 5000 (configurable)
- 🛡️ Secure by design: minimal permissions, no database, no tracking

### Ready to get started?

Follow the one-line installer and be up and running in under a minute.

```bash
curl -fsSL https://raw.githubusercontent.com/anoniemerd/ticc-dash/main/install_ticc_dash.sh | bash
```
