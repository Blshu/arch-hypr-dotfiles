# ❄️ Blshu's Arch Linux & Hyprland Dotfiles

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=wayland&logoColor=black)
![Quickshell](https://img.shields.io/badge/Quickshell-QML-83B2FF?style=for-the-badge&logo=qt&logoColor=black)

Minimalist dark-themed desktop environment built on **Arch Linux**, **Hyprland (Lua)**, and a **custom Quickshell** desktop shell — replacing Waybar, SwayNC, SwayOSD, and external app launchers with unified QML components.

---

## ✨ Features

* **Unified Top Bar (`Bar.qml`):** Workspaces, active window/arch tooltip, system tray, and expandable clock pill.
* **Expandable Dashboard (`Super + D`):** Profile card, real-time MPRIS album art & playback controls, and monthly calendar.
* **Control Center & Notification History (`Super + C`):** Quick Ethernet/Sound toggles, PipeWire volume & `brightnessctl` sliders, DND toggle, and integrated notification history list.
* **Side Dock App Launcher (`Super + P`):** Minimalist left-edge icon dock launcher.
* **Built-in DBus Notification Server (`NotificationPopup.qml`):** Custom toast popups with urgency styling and action buttons.
* **Overlay Volume OSD (`VolumeOsd.qml`):** Non-intrusive bottom pill OSD (`exclusiveZone: 0`) triggered automatically on PipeWire volume/mute changes.
* **Themed Hyprlock (`hyprlock.conf`):** Live desktop screenshot blur, circular avatar, and real-time `playerctl` media widget.

---

## 📁 Structure

```text
dotfiles/
├── hypr/
│   └── .config/hypr/          # hyprland.lua, hyprlock.conf, now_playing.sh
└── quickshell/
    └── .config/quickshell/    # shell.qml, Bar.qml, ControlCenter.qml, AppLauncher.qml, etc.
---

## ⌨️ Keybinds
Mod + D: Toggle Expandable Dashboard
Mod + C: Toggle Control Center & Notfication History
Mod + P: Toggle Side Dock App Launcher
Mod + L: Lock Screen (hyprlock)

## 🚀 Installation
### 1. Install Dependencies
```bash
sudo pacman -S hyprland hyprlock quickshell pipewire wireplumber playerctl brightnessctl stow ttf-jetbrains-mono-nerd
```

### 2. Clone & Link with GNU Stow
```bash

git clone [https://github.com/Blshu/dotfiles.git](https://github.com/Blshu/dotfiles.git) ~/dotfiles
cd ~/dotfiles
stow hypr quickshell
``

---
