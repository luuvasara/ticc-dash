# Changelog

Versions are dates (yyyy.mm.dd plus a letter for more than one release on a day).

## 2026.12.16b

### Fixed
- The container image could not read a chronyd running on the host ("Could not open connection to daemon", #8).
  chronyd's socket directory is open only to its own user (on Debian and Ubuntu `_chrony`), and chronyc started as
  root switches to the image's `chrony` user, which has a different uid. The image now starts the web server as the
  user and group that own the mounted socket directory, and warns in the log when that directory is not writable.

## 2026.12.16a

### Fixed
- The installer stopped at the sudo step on Ubuntu 26.04 ("unknown setting: 'log_allowed'", #18). Ubuntu 26.04 uses
  sudo-rs, which does not support the settings that keep each chronyc call out of the journal. The installer now
  adds them only when the local `visudo` accepts them; with sudo-rs each call is logged.

## 2026.12.14a

### Security
- Client hostnames and time source names are now escaped before they are shown on the page. A hostname comes from the
  reverse DNS of the client's address, so whoever controls that DNS record could put HTML or script into the
  dashboard of anyone viewing it. Update if your NTP server serves clients on networks you do not control.
- `python3 ticc-dash.py` no longer starts the Flask debugger, which accepted connections from the network.
  Set `FLASK_DEBUG=1` for local development. The installer and the container image use gunicorn and were not affected.

### Added
- Time sync panel: whether the server is synchronised and to what, every chrony source with its reach register, GPS
  status, and history graphs (#12). sudo no longer writes journal lines for every chronyc call.
- Sort by NTP packet count (#6, thanks @pwarren).
- Separate hostname and IP address columns, sort by hostname (#10, thanks @eissen-nessie). Hostnames are looked up by
  the app with a cached reverse DNS lookup; `CHRONY_RESOLVE_NAMES=false` shows addresses only.
- The page works without internet access: Bootstrap, jQuery and Chart.js are served from `static/vendor/` (#14).
- The documentation from ticc-dash.org is now in [docs/](docs/index.md) (#15).
- A chronyc error is shown in the client table instead of an empty list.
- A footer with the version, maintainer, original author, licence, and links to the source, the changelog and
  private security reporting. It replaces the info button, whose link pointed at ticc-dash.org.
- A container image for amd64, arm64 and armv7 is published to ghcr.io/luuvasara/ticc-dash with each release
  (the release workflow from #9 now uses the GitHub registry and needs no secrets).
- Tests with a fake chronyc, and a CI workflow. The idea of a mock chronyc comes from the ChronoGuard fork by OneByJorah.

### Fixed
- Expand/Collapse all with a host listed under two addresses, or with saved rows no longer listed (#7).
- The client list needs one chronyc call per refresh instead of two, and a hostname can no longer be shown next to
  another client's address.
- Docker: the image looks for the chrony socket where the README mounts it, and the image includes `static/`.
  The README's read-only mount did not work and is now writable (#8).
- The installer downloads from luuvasara/ticc-dash, and a re-run upgrades files that changed, keeping a `.bak` copy.
  The idea comes from the arunderwood fork.
