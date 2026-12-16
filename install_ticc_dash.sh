#!/usr/bin/env bash
# ==========================================
#  TICC-DASH Installer
#  - Installs into /opt/ticc-dash
#  - Uses current user
#  - Creates venv and installs Flask + Gunicorn
#  - Downloads ticc-dash.py, logo and page assets from GitHub;
#    a re-run replaces files that changed (previous copy kept as .bak)
#  - Sets up and enables a systemd service
# ==========================================

set -euo pipefail

APP_NAME="TICC-DASH"
APP_DIR="/opt/ticc-dash"
VENV_DIR="$APP_DIR/venv"
SERVICE_NAME="ticc-dash.service"
SERVICE_FILE="/etc/systemd/system/$SERVICE_NAME"
SUDOERS_FILE="/etc/sudoers.d/ticc-dash"

# Sources in repo
REPO_RAW_PY="https://raw.githubusercontent.com/luuvasara/ticc-dash/main/ticc-dash.py"
REPO_RAW_LOGO="https://raw.githubusercontent.com/luuvasara/ticc-dash/main/static/img/ticc-dash-logo.png"
REPO_RAW_VENDOR="https://raw.githubusercontent.com/luuvasara/ticc-dash/main/static/vendor"
VENDOR_FILES="bootstrap-5.3.0.min.css jquery-3.6.0.min.js chart-4.4.1.umd.js LICENSE.bootstrap LICENSE.jquery LICENSE.chartjs"

USER_NAME="$(whoami)"

log()  { printf "\n\033[1;34m%s\033[0m\n" "$*"; }
ok()   { printf "\033[1;32m%s\033[0m\n" "$*"; }
warn() { printf "\n\033[1;33m%s\033[0m\n" "$*"; }
run()  { echo "  $*"; eval "$*"; }

# fetch URL DEST: download to a temporary file next to DEST, then replace DEST only if the
# content changed, keeping the previous copy as DEST.bak. A re-run therefore upgrades.
fetch() {
  local url="$1" dest="$2" tmp
  tmp="$(mktemp "$dest.XXXXXX")"
  if ! curl -fsSL "$url" -o "$tmp"; then
    rm -f "$tmp"
    echo "❌ Download failed: $url"
    return 1
  fi
  if [ -f "$dest" ] && cmp -s "$tmp" "$dest"; then
    rm -f "$tmp"
    echo "  = $(basename "$dest") is up to date"
  else
    if [ -f "$dest" ]; then
      cp -p "$dest" "$dest.bak"
      echo "  ↑ $(basename "$dest") updated (previous copy: $(basename "$dest").bak)"
    else
      echo "  + $(basename "$dest") downloaded"
    fi
    chmod 644 "$tmp"
    mv "$tmp" "$dest"
  fi
}

trap 'echo "❌ Installation aborted."; exit 1' ERR

echo "=========================================="
echo "  🚀 Installing $APP_NAME"
echo "=========================================="

# 1) Dependencies
log "📦 Installing dependencies..."
run "sudo apt update -y"
run "sudo apt install -y python3 python3-venv python3-pip chrony nginx curl"
ok "✅ Dependencies installed."

# 2) Sudo for chronyc
log "🔐 Configuring sudo permission for chronyc..."
# The dashboard polls chronyc every second; with sudo (sudo.ws) the Defaults line stops each poll
# from writing a sudo log line plus a PAM session open/close pair to the journal. sudo-rs (the
# default sudo on Ubuntu 26.04) does not know these settings and rejects the whole file, so the
# line is only written when the local visudo accepts it.
SUDOERS_RULE="$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/chronyc"
SUDOERS_QUIET='Defaults!/usr/bin/chronyc !log_allowed, !pam_session'
SUDOERS_TMP="$(mktemp)"
printf '%s\n' "$SUDOERS_QUIET" "$SUDOERS_RULE" > "$SUDOERS_TMP"
if ! VISUDO_OUT="$(sudo visudo -cf "$SUDOERS_TMP" 2>&1)"; then
  warn "ℹ️  This sudo does not accept the setting that keeps chronyc calls out of the log:"
  printf '%s\n' "$VISUDO_OUT" | sed 's/^/  /'
  echo "  (sudo-rs, the default sudo on Ubuntu 26.04, has no such setting.) Writing the rule without it;"
  echo "  sudo may log each chronyc call."
  printf '%s\n' "$SUDOERS_RULE" > "$SUDOERS_TMP"
  run "sudo visudo -cf '$SUDOERS_TMP'"
fi
if sudo test -f "$SUDOERS_FILE" && sudo cmp -s "$SUDOERS_TMP" "$SUDOERS_FILE"; then
  ok "✅ Sudo rule already exists."
else
  run "sudo install -o root -g root -m 440 '$SUDOERS_TMP' '$SUDOERS_FILE'"
  ok "✅ Sudo rule added."
fi
rm -f "$SUDOERS_TMP"

# 3) Project dir
log "📁 Creating project directory at $APP_DIR..."
run "sudo mkdir -p '$APP_DIR/static/img' '$APP_DIR/static/vendor'"
run "sudo chown -R '$USER_NAME':'$USER_NAME' '$APP_DIR'"
ok "✅ Project directory ready."

# 4) venv + Python deps
log "🐍 Setting up Python virtual environment..."
if [ ! -d "$VENV_DIR" ]; then
  run "python3 -m venv '$VENV_DIR'"
fi
run "source '$VENV_DIR/bin/activate' && pip install --upgrade pip && pip install flask gunicorn && deactivate"
ok "✅ Virtual environment ready."

# 5) App + Logo
log "🎨 Downloading logo asset..."
fetch "$REPO_RAW_LOGO" "$APP_DIR/static/img/ticc-dash-logo.png"

log "📦 Downloading page assets (Bootstrap, jQuery, Chart.js), so the page loads without internet access..."
for f in $VENDOR_FILES; do
  fetch "$REPO_RAW_VENDOR/$f" "$APP_DIR/static/vendor/$f"
done
ok "✅ Page assets in $APP_DIR/static/vendor"

# The application last: if an asset download fails, the installed version keeps running with what it needs.
log "⬇️  Downloading application file..."
fetch "$REPO_RAW_PY" "$APP_DIR/ticc-dash.py"

# 6) systemd service
log "⚙️  Creating systemd service..."
run "sudo bash -c 'cat > \"$SERVICE_FILE\" <<EOF
[Unit]
Description=$APP_NAME - Time Information of Chrony Clients Dashboard
After=network.target

[Service]
User=$USER_NAME
WorkingDirectory=$APP_DIR
ExecStart=$VENV_DIR/bin/gunicorn --bind 0.0.0.0:5000 ticc-dash:app
Restart=always
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
EOF'"

run "sudo systemctl daemon-reload"
run "sudo systemctl enable '$SERVICE_NAME'"
run "sudo systemctl restart '$SERVICE_NAME'"
ok "✅ Service started successfully."

# 7) Summary
echo
echo "=========================================="
ok "🎉 Installation complete!"
echo
echo "📍 Directory:     $APP_DIR"
echo "📄 App file:      $APP_DIR/ticc-dash.py"
echo "🖼️  Logo:          $APP_DIR/static/img/ticc-dash-logo.png"
echo "🧠 App object:    ticc-dash:app"
echo "🧩 Service:       $SERVICE_NAME"
echo
IP_ADDR="$(hostname -I 2>/dev/null | awk '{print $1}')"
echo "🌐 Access via:    http://$IP_ADDR:5000/"
echo
echo "🔎 Manage service:"
echo "  • sudo systemctl status $SERVICE_NAME"
echo "  • sudo systemctl restart $SERVICE_NAME"
echo "  • sudo journalctl -u $SERVICE_NAME -f"
echo "=========================================="
