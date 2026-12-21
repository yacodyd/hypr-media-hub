# Hypr Media Hub

It runs natively on Wayland (`gtk4` + `gtk4-layer-shell`), sits around ~35 MB of RAM when idle, and stays completely hidden from your clips and recordings while keeping your FPS/stats overlay visible.

> **Note:** It is expected for Hypr Media Hub to not work as intended on GNOME (GNOME Wayland does not support `wlr-layer-shell` for always-on-top overlays). For the intended overlay experience, use a `wlr-layer-shell` compositor such as **Hyprland**, **Sway**, **Niri**, or **Wayfire**.

### What it does
- **Instant Replay & Recording:** Uses `gpu-screen-recorder` with a RAM replay buffer (30s, 60s, or 120s) so it doesnt chew through your SSD, plus quick full-screen recording and mic toggle.
- **Draggable Stats HUD:** Shows live FPS (reads silent MangoHud logs), CPU %, RAM, GPU %, and temps. You can drag it wherever you want or turn on click-through mode so it never gets in the way of your mouse.
- **Hardware RGB Toggle (OpenRGB):** Lets you turn your motherboard, RAM, and fan RGB on or off straight from the bar with one click, no need to keep the OpenRGB GUI open in the background.
- **Quick Media Controls:** Open your clips/recordings folder or play your last clip right away in `mpv`.
- **Customizable:** Change accent colors, switch between pill or card styles, tweak opacity, rebind your shortcuts straight from the settings menu, and drag every window where you want it.

### Install

If you dont have `git` installed yet, pick your distro:

**Arch / CachyOS**
```bash
sudo pacman -S git
```

**Fedora**
```bash
sudo dnf install git
```

**Debian / Ubuntu**
```bash
sudo apt install git
```

Then clone and run the installer:
```bash
git clone https://github.com/yacodyd/hypr-media-hub.git
cd hypr-media-hub
./install.sh
```

The install script detects your package manager (Arch, Fedora, Debian/Ubuntu, openSUSE, Void, Alpine) and asks if you want to install the required dependencies and recommended extras (`mangohud`, `mpv`, `openrgb`, `gamemode`).
