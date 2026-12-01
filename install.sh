#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PACKAGES=(
  # Wayland WM & Bar
  sway
  swaybg
  waybar
  fuzzel
  foot

  # Audio & Brightness
  pipewire
  pipewire-pulse
  wireplumber
  brightnessctl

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

echo "[3/4] Installing SDDM theme and Sway session config..."
if [ -d "$DOTFILES_DIR/system/sddm-themes/sddm-wired-theme" ]; then
  sudo mkdir -p /usr/share/sddm/themes
  sudo cp -r "$DOTFILES_DIR/system/sddm-themes/sddm-wired-theme" /usr/share/sddm/themes/
fi

if [ -f "$DOTFILES_DIR/system/sddm.conf.d/10-sway-session.conf" ]; then
  sudo mkdir -p /etc/sddm.conf.d
  sudo cp "$DOTFILES_DIR/system/sddm.conf.d/10-sway-session.conf" /etc/sddm.conf.d/
fi

if [ -f "$DOTFILES_DIR/system/systemd/battery-charge-threshold.service" ]; then
  sudo cp "$DOTFILES_DIR/system/systemd/battery-charge-threshold.service" /etc/systemd/system/
  sudo systemctl daemon-reload
  sudo systemctl enable battery-charge-threshold.service
fi

echo "[4/4] Enabling SDDM and creating ~/Pictures..."
mkdir -p "$HOME/Pictures"
sudo systemctl enable sddm

echo "Done! Reboot or run 'swaymsg reload' to apply."
