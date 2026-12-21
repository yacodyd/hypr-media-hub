#!/usr/bin/env bash
set -e

echo "=========================================="
echo "      Hypr Media Hub — Universal Setup    "
echo "=========================================="
echo ""

install_core() {
    if command -v pacman &>/dev/null; then
        sudo pacman -S --needed python python-gobject python-cairo gtk4 libadwaita gtk4-layer-shell gpu-screen-recorder libnotify
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify
        sudo dnf install -y gpu-screen-recorder 2>/dev/null || {
            command -v flatpak &>/dev/null && flatpak install -y flathub com.dec05eba.gpu_screen_recorder || true
        }
    elif command -v apt &>/dev/null; then
        sudo apt update
        sudo apt install -y python3 python3-gi python3-cairo gir1.2-gtk-4.0 gir1.2-adw-1 gir1.2-gtk4layershell-1.0 libnotify-bin
        sudo apt install -y gpu-screen-recorder 2>/dev/null || {
            sudo apt install -y flatpak
            flatpak remote-add --if-not-exists flathub https://flathub.org
            flatpak install -y flathub com.dec05eba.gpu_screen_recorder
        }
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell gpu-screen-recorder libnotify-tools
    elif command -v xbps-install &>/dev/null; then
        sudo xbps-install -Sy python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell gpu-screen-recorder libnotify
    elif command -v apk &>/dev/null; then
        sudo apk add python3 py3-gobject3 py3-cairo gtk4.0 libadwaita gtk4-layer-shell libnotify
    elif [ -f /etc/NIXOS ]; then
        echo "NixOS detected! Add: pkgs.python3Packages.pygobject3 pkgs.python3Packages.pycairo pkgs.gtk4 pkgs.libadwaita pkgs.gtk4-layer-shell pkgs.gpu-screen-recorder pkgs.libnotify"
    else
        echo "Please install: python3, PyGObject, pycairo, gtk4, libadwaita, gtk4-layer-shell, gpu-screen-recorder, libnotify"
    fi
}

install_bonus() {
    if command -v pacman &>/dev/null; then
        sudo pacman -S --needed openrgb mangohud lib32-mangohud mpv gamemode
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y openrgb mangohud mpv gamemode
    elif command -v apt &>/dev/null; then
        sudo apt install -y openrgb mangohud mpv gamemode
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y OpenRGB mangohud mpv gamemode
    elif command -v xbps-install &>/dev/null; then
        sudo xbps-install -Sy OpenRGB MangoHud mpv gamemode
    elif command -v apk &>/dev/null; then
        sudo apk add mangohud mpv gamemode
    fi

    mkdir -p ~/.config/MangoHud ~/mangohud
    if [ ! -f ~/.config/MangoHud/MangoHud.conf ]; then
        cat <<EOF > ~/.config/MangoHud/MangoHud.conf
fps_only
alpha=0.0
background_alpha=0.0
font_size=1
position=bottom-right
output_folder=$HOME/mangohud
log_interval=200
toggle_logging=Shift_L+F2
autostart_log=1
log_duration=0
blacklist=quickshell,qs,steam,steamwebhelper,lutris,EpicGamesLauncher,EpicWebHelper,discord,brave,kitty,mpv,gpu-screen-recorder
EOF
    fi
}

if [[ "$1" != "--update" ]]; then
    read -r -p "1) Install required dependencies (GTK4, pycairo, gtk4-layer-shell, gpu-screen-recorder)? [Y/n]: " req_ans
    [[ ! "$req_ans" =~ ^[Nn]$ ]] && install_core

    echo ""
    echo "NOTE: The following packages are HIGHLY RECOMMENDED — without them, live in-game FPS,"
    echo "      instant clip/recording playback, and motherboard RGB toggling will be disabled:"
    echo "      • MangoHud (live FPS in Stats HUD)"
    echo "      • mpv (Last Clip / Last Rec instant playback)"
    echo "      • OpenRGB (RGB toggle pill)"
    echo "      • GameMode (optional performance optimization)"
    read -r -p "2) Install highly recommended feature packages? [Y/n]: " bonus_ans
    [[ ! "$bonus_ans" =~ ^[Nn]$ ]] && install_bonus
fi

echo ""
echo "Installing Hypr Media Hub..."
mkdir -p ~/.local/bin ~/.local/share/hypr-media-hub ~/.local/share/applications ~/.local/share/icons/hicolor/scalable/apps ~/Videos/Clips ~/Videos/Recordings
install -m 755 bin/hypr-media-hub ~/.local/bin/hypr-media-hub
install -m 755 bin/hypr-clip-save ~/.local/bin/hypr-clip-save
install -m 755 bin/hypr-rec-toggle ~/.local/bin/hypr-rec-toggle
install -m 644 share/style.css ~/.local/share/hypr-media-hub/style.css
install -m 644 share/icon.svg ~/.local/share/icons/hicolor/scalable/apps/hypr-media-hub.svg
install -m 644 share/hypr-media-hub.desktop ~/.local/share/applications/hypr-media-hub.desktop
[ -f /usr/share/icons/hicolor/index.theme ] && [ ! -f ~/.local/share/icons/hicolor/index.theme ] && cp /usr/share/icons/hicolor/index.theme ~/.local/share/icons/hicolor/index.theme || true
[ -d .git ] && cp -r .git ~/.local/share/hypr-media-hub/ && install -m 755 install.sh ~/.local/share/hypr-media-hub/ && cp -r bin share ~/.local/share/hypr-media-hub/
update-desktop-database ~/.local/share/applications 2>/dev/null || true

# Verify required tools
for cmd in python3 gpu-screen-recorder; do
    command -v "$cmd" &>/dev/null || echo "WARNING: $cmd not found in PATH."
done

# Auto-link owned Hyprland include file if Hyprland is present
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] || [ -f ~/.config/hypr/hyprland.conf ]; then
    mkdir -p ~/.config/hypr
    touch ~/.config/hypr/hypr-media-hub.conf
    if [ -f ~/.config/hypr/hyprland.conf ] && ! grep -q "hypr-media-hub.conf" ~/.config/hypr/hyprland.conf; then
        printf "
source = ~/.config/hypr/hypr-media-hub.conf
" >> ~/.config/hypr/hyprland.conf
        echo "-> Linked ~/.config/hypr/hypr-media-hub.conf in ~/.config/hypr/hyprland.conf"
    fi
fi

if [ -f ~/.config/caelestia/hypr-user.lua ] && ! grep -q hypr-media-hub.conf ~/.config/caelestia/hypr-user.lua; then
    echo "hl.raw('source = ~/.config/hypr/hypr-media-hub.conf')" >> ~/.config/caelestia/hypr-user.lua
fi
echo "Done!"
