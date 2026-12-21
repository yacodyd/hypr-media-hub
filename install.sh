#!/usr/bin/env bash
set -e
read -r -p "Install required + recommended apps (MangoHud, mpv, OpenRGB, GameMode)? [Y/n]: " a
if [[ ! "$a" =~ ^[Nn]$ ]]; then
  command -v pacman &>/dev/null && sudo pacman -S --needed python python-gobject gtk4 libadwaita gtk4-layer-shell gpu-screen-recorder libnotify openrgb mangohud lib32-mangohud mpv gamemode
  command -v dnf &>/dev/null && sudo dnf install -y python3 python3-gobject gtk4 libadwaita gtk4-layer-shell gpu-screen-recorder libnotify openrgb mangohud mpv gamemode
  command -v apt &>/dev/null && sudo apt update && sudo apt install -y python3 python3-gi gir1.2-gtk-4.0 gir1.2-adw-1 gir1.2-gtk4layershell-1.0 libnotify-bin openrgb mangohud mpv gamemode
fi
mkdir -p ~/.local/bin ~/.local/share/hypr-media-hub ~/.local/share/applications ~/Videos/Clips ~/Videos/Recordings
install -m 755 bin/* ~/.local/bin/
install -m 644 share/style.css ~/.local/share/hypr-media-hub/
install -m 644 share/hypr-media-hub.desktop ~/.local/share/applications/
echo "Done!"
