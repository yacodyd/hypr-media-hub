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
        sudo pacman -S --needed python python-gobject python-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v apt &>/dev/null; then
        sudo apt update
        sudo apt install -y python3 python3-gi python3-cairo gir1.2-gtk-4.0 gir1.2-adw-1 gir1.2-gtk4layershell-1.0 libnotify-bin
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify-tools
    elif command -v xbps-install &>/dev/null; then
        sudo xbps-install -Sy python3 python3-gobject python3-cairo gtk4 libadwaita gtk4-layer-shell libnotify
    elif command -v apk &>/dev/null; then
        sudo apk add python3 py3-gobject3 py3-cairo gtk4.0 libadwaita gtk4-layer-shell libnotify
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
        if command -v pacman &>/dev/null || command -v zypper &>/dev/null || command -v xbps-install &>/dev/null; then
            pkg_install gpu-screen-recorder
        elif command -v dnf &>/dev/null; then
            sudo dnf install -y gpu-screen-recorder 2>/dev/null || {
                sudo dnf install -y flatpak
                flatpak remote-add --if-not-exists flathub https://flathub.org
                flatpak install -y flathub com.dec05eba.gpu_screen_recorder
            }
        elif command -v apt &>/dev/null; then
            sudo apt install -y gpu-screen-recorder 2>/dev/null || {
                sudo apt install -y flatpak
                flatpak remote-add --if-not-exists flathub https://flathub.org
                flatpak install -y flathub com.dec05eba.gpu_screen_recorder
            }
        else
            pkg_install gpu-screen-recorder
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

if command -v gnome-shell &>/dev/null; then
    EXT_DIR="$HOME/.local/share/gnome-shell/extensions/hypr-media-hub-ontop@yacodyd"
    mkdir -p "$EXT_DIR"
    cat <<EOF > "$EXT_DIR/metadata.json"
{
  "uuid": "hypr-media-hub-ontop@yacodyd",
  "name": "Hypr Media Hub Always-On-Top",
  "description": "Keeps Hypr Media Hub overlays above other windows on GNOME",
  "shell-version": ["45", "46", "47", "48", "49", "50", "51", "52"]
}
EOF
    cat <<EOF > "$EXT_DIR/extension.js"
import Meta from 'gi://Meta';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

export default class HyprMediaHubOnTop extends Extension {
    _promote(win) {
        if (!win) return;
        const t = win.get_title() || '';
        if (t === 'Media Hub' || t === 'Hub Settings' || t === 'Stats HUD') {
            Meta.later_add(Meta.LaterType.BEFORE_REDRAW, () => {
                try { win.make_above(); win.stick(); } catch (e) {}
                return false;
            });
        }
    }
    _watch(win) {
        if (!win || win._hmhWatched) return;
        win._hmhWatched = true;
        this._promote(win);
        win.connect('notify::title', () => this._promote(win));
        const actor = win.get_compositor_private();
        if (actor) {
            actor.connect('first-frame', () => this._promote(win));
        }
    }
    enable() {
        for (const actor of global.get_window_actors()) {
            this._watch(actor.meta_window);
        }
        this._id = global.display.connect('window-created', (_d, win) => this._watch(win));
    }
    disable() {
        if (this._id) {
            global.display.disconnect(this._id);
            this._id = null;
        }
    }
}
EOF
    gsettings set org.gnome.shell disable-user-extensions false 2>/dev/null || true
    gsettings set org.gnome.shell disable-extension-version-validation true 2>/dev/null || true
    gnome-extensions enable hypr-media-hub-ontop@yacodyd 2>/dev/null || true
fi

echo "Done!"
