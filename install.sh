#!/usr/bin/env bash
# =============================================================
#  install.sh - Syringe Pump Monitor installer
#  Target: Raspberry Pi 4B, Raspberry Pi OS (Debian 13 "Trixie")
#
#  Usage (from inside the cloned repository):
#    ./install.sh              install / repair
#    ./install.sh --uninstall  remove desktop and menu shortcuts
# =============================================================
set -euo pipefail

APP_NAME="Syringe Pump Monitor"
APP_ID="syringe-pump-monitor"
APP_SCRIPT="syringe_pump_3ch_python.py"
LAUNCHER="run_pump_monitor.sh"

APP_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
MENU_FILE="$HOME/.local/share/applications/${APP_ID}.desktop"
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
DESKTOP_DIR="${DESKTOP_DIR:-$HOME/Desktop}"
DESKTOP_FILE="${DESKTOP_DIR}/${APP_ID}.desktop"

info() { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die()  { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

# ---------- Uninstall ----------
if [[ "${1:-}" == "--uninstall" ]]; then
    info "Removing shortcuts"
    rm -f "$MENU_FILE" "$DESKTOP_FILE"
    update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
    echo "Shortcuts removed. The repository folder was left in place:"
    echo "  $APP_DIR"
    echo "Delete that folder manually if you no longer need the program."
    exit 0
fi

# ---------- Sanity checks ----------
if [[ $EUID -eq 0 ]]; then
    die "Do not run this script with sudo. Run it as your normal user; it will ask for sudo when needed."
fi

if [[ ! -f "$APP_DIR/$APP_SCRIPT" ]]; then
    die "$APP_SCRIPT not found in $APP_DIR. Run install.sh from inside the cloned repository."
fi

if [[ ! -f "$APP_DIR/$LAUNCHER" ]]; then
    die "$LAUNCHER not found in $APP_DIR. Make sure you have the latest version of the repository."
fi

if ! grep -qi 'raspberry' /proc/device-tree/model 2>/dev/null; then
    warn "This does not appear to be a Raspberry Pi. Installation will continue."
fi

if command -v lsb_release >/dev/null 2>&1; then
    info "Detected OS: $(lsb_release -ds)"
fi

# ---------- System packages ----------
info "Installing system packages (you may be asked for your password)"
sudo apt-get update
sudo apt-get install -y python3 python3-serial python3-tk

# ---------- Serial port permission ----------
NEED_RELOGIN=0
if ! id -nG "$USER" | tr ' ' '\n' | grep -qx dialout; then
    info "Adding $USER to the 'dialout' group (needed for serial port access)"
    sudo usermod -aG dialout "$USER"
    NEED_RELOGIN=1
fi

# ---------- Make scripts executable ----------
info "Setting file permissions"
chmod +x "$APP_DIR/$LAUNCHER" "$APP_DIR/$APP_SCRIPT"
[[ -f "$APP_DIR/install.sh" ]] && chmod +x "$APP_DIR/install.sh"

# ---------- Verify Python dependencies ----------
info "Verifying Python dependencies"
if ! python3 -c "import serial, tkinter" 2>/dev/null; then
    die "Python could not import pyserial or tkinter. Check the apt output above."
fi
echo "OK: python3 $(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))'), pyserial and tkinter available."

# ---------- Desktop entry contents ----------
make_desktop_entry() {
    cat <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=${APP_NAME}
Comment=Monitor and log Arduino-controlled syringe pumps
Exec="${APP_DIR}/${LAUNCHER}"
Path=${APP_DIR}
Icon=applications-science
Terminal=false
Categories=Science;Utility;
StartupNotify=true
EOF
}

# ---------- Menu shortcut ----------
info "Creating application menu entry"
mkdir -p "$(dirname "$MENU_FILE")"
make_desktop_entry > "$MENU_FILE"
chmod +x "$MENU_FILE"
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

# ---------- Desktop shortcut ----------
info "Creating desktop shortcut"
mkdir -p "$DESKTOP_DIR"
make_desktop_entry > "$DESKTOP_FILE"
chmod +x "$DESKTOP_FILE"

# Mark the launcher as trusted so the desktop does not show it as untrusted
if command -v gio >/dev/null 2>&1; then
    gio set "$DESKTOP_FILE" metadata::trusted true 2>/dev/null || \
        warn "Could not mark the desktop shortcut as trusted. If it shows a warning when clicked, right-click it and choose 'Allow Launching'."
fi

# ---------- Done ----------
info "Installation complete"
echo "Menu entry:   $MENU_FILE"
echo "Desktop icon: $DESKTOP_FILE"
if [[ $NEED_RELOGIN -eq 1 ]]; then
    echo
    echo "IMPORTANT: You were added to the 'dialout' group. Log out and back in,"
    echo "or reboot, before connecting to the Arduino."
fi
echo
echo "Launch the program from the desktop icon or from the application menu."
echo "To remove the shortcuts later, run: ./install.sh --uninstall"
echo "If you need to update the program, pull the latest changes from the repository and run this install script again."