#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_REPO="https://github.com/faisalhsn/sddm-wired-theme.git"
THEME_DEST="/usr/share/sddm/themes/sddm-wired-theme"

PACKAGES=(
  # Base & Git
  git

  # Wayland WM & Bar
  sway
  swaybg
  swayidle
  swaylock
  waybar
  fuzzel
  foot

  # Audio, Brightness & Power Profiles
  pipewire
  pipewire-pulse
  wireplumber
  brightnessctl
  power-profiles-daemon

  # Screenshots, Image Viewer & Clipboard
  grim
  slurp
  qimgv
  cliphist
  wl-clipboard

  # Network TUI & Fonts
  network-manager
  fonts-noto

  # Display Manager & Qt 6 QML dependencies for sddm-wired-theme
  sddm
  qml6-module-qtmultimedia
  qml6-module-qtquick-controls
  qml6-module-qtquick-layouts
)

echo "[1/4] Installing minimal Debian packages..."
sudo apt update
sudo apt install -y --no-install-recommends "${PACKAGES[@]}"

echo "[2/4] Symlinking user configs into ~/.config..."
mkdir -p "$HOME/.config"
for dir in "$DOTFILES_DIR/.config"/*; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  target="$HOME/.config/$name"

  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mv "$target" "${target}.bak.$(date +%Y%m%d-%H%M%S)"
  fi
  ln -sfn "$dir" "$target"
  echo "  Linked ~/.config/$name -> $dir"
done

echo "[3/4] Pulling sddm-wired-theme and applying system configs..."
TMP_THEME="$(mktemp -d)"
trap 'rm -rf "$TMP_THEME"' EXIT
git clone --depth 1 "$THEME_REPO" "$TMP_THEME/sddm-wired-theme"
rm -rf "$TMP_THEME/sddm-wired-theme/.git"
sudo mkdir -p /usr/share/sddm/themes
sudo rm -rf "$THEME_DEST"
sudo mv "$TMP_THEME/sddm-wired-theme" "$THEME_DEST"

if [ -f "$DOTFILES_DIR/system/sddm.conf.d/10-sway-session.conf" ]; then
  sudo mkdir -p /etc/sddm.conf.d
  sudo cp "$DOTFILES_DIR/system/sddm.conf.d/10-sway-session.conf" /etc/sddm.conf.d/
fi

if [ -f "$DOTFILES_DIR/system/logind.conf.d/lid-suspend.conf" ]; then
  sudo mkdir -p /etc/systemd/logind.conf.d
  sudo cp "$DOTFILES_DIR/system/logind.conf.d/lid-suspend.conf" /etc/systemd/logind.conf.d/
fi

if [ -f "$DOTFILES_DIR/system/udev.rules.d/99-power-profile.rules" ]; then
  sudo mkdir -p /etc/udev/rules.d
  sudo cp "$DOTFILES_DIR/system/udev.rules.d/99-power-profile.rules" /etc/udev/rules.d/
  sudo udevadm control --reload-rules
fi

if [ -f "$DOTFILES_DIR/system/systemd/battery-charge-threshold.service" ]; then
  sudo cp "$DOTFILES_DIR/system/systemd/battery-charge-threshold.service" /etc/systemd/system/
  sudo systemctl daemon-reload
  sudo systemctl enable battery-charge-threshold.service
fi

sudo systemctl enable power-profiles-daemon.service

echo "[4/4] Enabling SDDM and creating ~/Pictures..."
mkdir -p "$HOME/Pictures"
sudo systemctl enable sddm

echo "Done! Reboot or run 'swaymsg reload' to apply."
