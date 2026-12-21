# Hypr Media Hub

Lightweight Wayland gaming overlay & instant replay bar for **Hyprland** (built with GTK4 + `gtk4-layer-shell`, ~35 MB RAM idle).

<p align="center">
  <img src="share/screenshots/bar.png" alt="Hypr Media Hub Bar" width="820"><br><br>
  <img src="share/screenshots/stats-hud.png" alt="Stats HUD" width="460">
</p>

<p align="center">
  <img src="share/screenshots/settings-top.png" alt="Settings Top" width="380">
  <img src="share/screenshots/settings-bottom.png" alt="Settings Bottom" width="380">
</p>

> **Compatibility Note:** Designed for bare-metal `wlr-layer-shell` compositors (**Hyprland**, **Sway**, **Niri**, **Wayfire**). Non-`wlroots` desktops (GNOME, KDE) and virtual machines will show an in-app compatibility notice.

### Features
- **Instant Replay & Recording:** Uses `gpu-screen-recorder` (with automatic `wf-recorder` fallback) for RAM replay buffers (`30s` / `60s` / `120s`), full-screen recordings, and mic toggle.
- **Draggable Stats HUD:** Live FPS (via silent MangoHud logs), CPU %, RAM, GPU %, and temperatures with optional click-through mode and auto-open during games.
- **Hardware RGB Control (OpenRGB):** Toggle fan/case RGB on or off, pick custom colors, and adjust brightness in hardware `static` mode with persistent startup state.
- **Instant Media Playback:** Jump straight to your clips/recordings folders or play the latest clip/recording immediately in `mpv`.
- **Customizable & Self-Updating:** Switch themes (`Mono`, `Lavender`, `Teal`, `Sky`, `Peach`, `Rose`), toggle pill/card layouts, rebind shortcuts live, install missing extras from **Settings -> Recommended Apps**, and update with one click.

### Install

If you don't have `git` installed yet, install it for your distro first:

- **Arch / CachyOS:** `sudo pacman -S git`
- **Fedora:** `sudo dnf install git`
- **Debian / Ubuntu:** `sudo apt install git`
- **openSUSE:** `sudo zypper install git`
- **Void Linux:** `sudo xbps-install -S git`
- **Alpine:** `sudo apk add git`

Then clone and run the installer:
```bash
git clone https://github.com hypr-media-hub
./install.sh
```
