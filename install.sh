#!/usr/bin/env bash
set -e

echo "=========================================="
echo "      Hypr Media Hub — Universal Setup    "
echo "=========================================="
echo ""

pkg_install() {
    if command -v pacman &>/dev/null; then
        sudo pacman -S --needed "$@"
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y "$@"
    elif command -v apt &>/dev/null; then
        sudo apt install -y "$@"
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y "$@"
    elif command -v xbps-install &>/dev/null; then
        sudo xbps-install -Sy "$@"
    elif command -v apk &>/dev/null; then
        sudo apk add "$@"
    else
        echo "Please install manually: $*"
        return 1
    fi
}

install_core() {
    if command -v pacman &>/dev/null; then
        sudo pacman -S --needed git python python-gobject python-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y git python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v apt &>/dev/null; then
        sudo apt update
        sudo apt install -y git python3 python3-gi python3-cairo gir1.2-gtk-4.0 gir1.2-adw-1 gir1.2-gtk4layershell-1.0 libnotify-bin
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y git python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify-tools
    elif command -v xbps-install &>/dev/null; then
        sudo xbps-install -Sy git python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v apk &>/dev/null; then
        sudo apk add git python3 py3-gobject3 py3-cairo gtk4.0 libadwaita gtk4-layer-shell libnotify
    elif [ -f /etc/NIXOS ]; then
        echo "NixOS detected! Add: pkgs.python3Packages.pygobject3 pkgs.python3Packages.pycairo pkgs.gtk4 pkgs.libadwaita pkgs.gtk4-layer-shell pkgs.libnotify"
    else
        echo "Unsupported package manager. Install python3, PyGObject, pycairo, gtk4, libadwaita, and libnotify manually."
        exit 1
    fi
}

verify_core() {
    if ! command -v python3 &>/dev/null; then
        echo "ERROR: Essential dependency python3 is missing. Installation aborted."
        exit 1
    fi
    if ! python3 -c "import cairo, gi; gi.require_version('Gtk', '4.0'); gi.require_version('Adw', '1'); from gi.repository import Gtk, Adw" 2>/dev/null; then
        echo "ERROR: Essential GTK4 / Libadwaita / PyCairo Python bindings are missing. Installation aborted."
        exit 1
    fi
}

install_optional() {
    echo ""
    echo "Recommended Feature Packages (you can also install any skipped ones later from Settings):"

    read -r -p "  • Install gpu-screen-recorder (instant replay clips & screen recording)? [Y/n]: " ans_gsr
    if [[ ! "$ans_gsr" =~ ^[Nn]$ ]]; then
        gsr_ok=0
        if command -v pacman &>/dev/null || command -v zypper &>/dev/null || command -v xbps-install &>/dev/null; then
            pkg_install gpu-screen-recorder && gsr_ok=1 || gsr_ok=0
        elif command -v dnf &>/dev/null; then
            (sudo dnf install -y gpu-screen-recorder || (sudo dnf install -y flatpak && flatpak remote-add --if-not-exists flathub https://flathub.org && flatpak install -y flathub com.dec05eba.gpu_screen_recorder)) && gsr_ok=1 || gsr_ok=0
        elif command -v apt &>/dev/null; then
            (sudo apt install -y gpu-screen-recorder || (sudo apt install -y flatpak && flatpak remote-add --if-not-exists flathub https://flathub.org && flatpak install -y flathub com.dec05eba.gpu_screen_recorder)) && gsr_ok=1 || gsr_ok=0
        else
            pkg_install gpu-screen-recorder && gsr_ok=1 || gsr_ok=0
        fi

        if [[ "$gsr_ok" -eq 0 ]]; then
            echo ""
            read -r -p "gpu-screen-recorder cannot be installed on your device. Would you like to install wf-recorder instead? [Y/n]: " ans_wf
            if [[ ! "$ans_wf" =~ ^[Nn]$ ]]; then
                pkg_install wf-recorder || true
            fi
        fi
    fi

    read -r -p "  • Install MangoHud (live in-game FPS in Stats HUD)? [Y/n]: " ans_mango
    if [[ ! "$ans_mango" =~ ^[Nn]$ ]]; then
        if command -v pacman &>/dev/null; then
            pkg_install mangohud lib32-mangohud
        elif command -v xbps-install &>/dev/null; then
            pkg_install MangoHud
        else
            pkg_install mangohud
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
    fi

    read -r -p "  • Install mpv (instant Last Clip / Last Rec playback)? [Y/n]: " ans_mpv
    [[ ! "$ans_mpv" =~ ^[Nn]$ ]] && pkg_install mpv

    read -r -p "  • Install OpenRGB (motherboard / RAM / fan RGB toggle & color picker)? [Y/n]: " ans_rgb
    if [[ ! "$ans_rgb" =~ ^[Nn]$ ]]; then
        if command -v zypper &>/dev/null || command -v xbps-install &>/dev/null; then
            pkg_install OpenRGB
        else
            pkg_install openrgb
        fi
    fi

    read -r -p "  • Install GameMode (automatic game detection & CPU performance governor)? [Y/n]: " ans_gm
    [[ ! "$ans_gm" =~ ^[Nn]$ ]] && pkg_install gamemode
}

if [[ "$1" != "--update" ]]; then
    read -r -p "1) Install essential core dependencies (Python3, GTK4, Libadwaita, PyCairo, layer-shell)? [Y/n]: " req_ans
    if [[ "$req_ans" =~ ^[Nn]$ ]]; then
        echo "ERROR: Essential dependencies are required to run Hypr Media Hub. Installation cancelled."
        exit 1
    fi
    install_core
    verify_core
    install_optional
else
    verify_core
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
sed -i "s|^Icon=.*|Icon=$HOME/.local/share/icons/hicolor/scalable/apps/hypr-media-hub.svg|" ~/.local/share/applications/hypr-media-hub.desktop
[ -f /usr/share/icons/hicolor/index.theme ] && [ ! -f ~/.local/share/icons/hicolor/index.theme ] && cp /usr/share/icons/hicolor/index.theme ~/.local/share/icons/hicolor/index.theme || true
[ -d .git ] && rm -rf ~/.local/share/hypr-media-hub/.git && cp -r .git ~/.local/share/hypr-media-hub/ && install -m 755 install.sh ~/.local/share/hypr-media-hub/ && cp -r bin share ~/.local/share/hypr-media-hub/
update-desktop-database ~/.local/share/applications 2>/dev/null || true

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

echo "Done!"
