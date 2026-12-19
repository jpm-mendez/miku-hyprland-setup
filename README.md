<p align="center"><img src="assets/banner.gif" alt="Miku Desktop: Arch Linux, Hyprland, Light, Miku and Dark themes" width="100%"></p>

<h1 align="center">Miku Desktop</h1>

<p align="center"><strong>Miku energy. Arch discipline.</strong></p>

<p align="center">A Hatsune Miku themed Arch Linux + Hyprland desktop with live video wallpapers, three appearances, a custom Quickshell sidebar, a 4-tab floating dashboard, and draggable desktop widgets.</p>

<p align="center">
  <img src="https://img.shields.io/badge/-ARCH%20LINUX-1793D1?style=for-the-badge&logo=archlinux&logoColor=white" alt="Arch Linux">
  <img src="https://img.shields.io/badge/HYPRLAND-WAYLAND-00BDAD?style=for-the-badge&logo=hyprland&logoColor=051917" alt="Hyprland Wayland">
  <img src="https://img.shields.io/badge/QUICKSHELL-QML-E682A8?style=for-the-badge" alt="Quickshell QML">
  <img src="https://img.shields.io/badge/WAYBAR-TOP%20BAR-29141E?style=for-the-badge" alt="Waybar">
  <img src="https://img.shields.io/badge/MIKU%20CODE-MIT-7AA8F6?style=for-the-badge" alt="Miku code: MIT">
</p>

<p align="center">
  <a href="#showcase">Showcase</a> ·
  <a href="#features">Features</a> ·
  <a href="#controls">Controls</a> ·
  <a href="#install">Install</a> ·
  <a href="#customization">Customization</a> ·
  <a href="#documentation">Docs</a>
</p>

<p align="center"><em>Quiet by default. Everything one shortcut away.</em></p>

> [!NOTE]
> Miku Desktop is an opinionated Arch Linux + Hyprland configuration. It is not an ISO or a universal installer—review [docs/INSTALL.md](docs/INSTALL.md) and [docs/HARDWARE_PROFILE.md](docs/HARDWARE_PROFILE.md) before installing.

---

## Showcase

### Themes at a Glance

<table width="100%">
  <tr>
    <th width="33%" align="center"><a href="#light-theme">Light</a></th>
    <th width="33%" align="center"><a href="#miku-theme">Miku</a></th>
    <th width="33%" align="center"><a href="#dark-theme">Dark</a></th>
  </tr>
  <tr>
    <td><a href="#light-theme"><img src="assets/demo/light/main-screen.png" alt="Light theme overview" width="100%"></a></td>
    <td><a href="#miku-theme"><img src="assets/demo/miku/main-screen.png" alt="Miku theme overview" width="100%"></a></td>
    <td><a href="#dark-theme"><img src="assets/demo/dark/main-screen.png" alt="Dark theme overview" width="100%"></a></td>
  </tr>
  <tr>
    <td align="center"><em>Icy glass · Cyan accents</em></td>
    <td align="center"><em>Mint-teal surfaces · Pink accents</em></td>
    <td align="center"><em>Plum obsidian · Rose accents</em></td>
  </tr>
</table>

### Light Theme

> **Bright, airy, and calm.** Pale frosted-glass panels float over the snow-blossom wallpaper, with Miku cyan across workspace pills, progress rings, buttons, and light-mode terminal text.
>
> - **Wallpaper:** snow and cherry blossoms with Miku behind a folding fan
> - **Panels:** translucent white glass with soft shadows
> - **Accent:** cyan on active workspaces, gauges, charts, and Play button
> - **Terminal:** frosted light glass (`0.82` opacity) with cyan foreground and teal `btop` graphs

<p align="center">
  <img src="assets/demo/light/demo.webp" alt="Light theme demo" width="100%"><br>
  <sub><a href="assets/demo/light/demo.mp4">Watch MP4</a> · <a href="assets/demo/light/demo-1080p.mp4">1080p</a></sub>
</p>

<table width="100%">
  <tr>
    <th width="33%">Dashboard</th>
    <th width="33%">Media</th>
    <th width="33%">Performance</th>
  </tr>
  <tr>
    <td><img src="assets/demo/light/dashboard.png" alt="Light theme dashboard" width="100%"></td>
    <td><img src="assets/demo/light/media.png" alt="Light theme media controls" width="100%"></td>
    <td><img src="assets/demo/light/performance.png" alt="Light theme performance panel" width="100%"></td>
  </tr>
  <tr>
    <th>Weather</th>
    <th>Terminal</th>
    <th>Main Screen</th>
  </tr>
  <tr>
    <td><img src="assets/demo/light/weather.png" alt="Light theme weather widget" width="100%"></td>
    <td><img src="assets/demo/light/terminal.png" alt="Light theme terminal" width="100%"></td>
    <td><img src="assets/demo/light/main-screen.png" alt="Light theme main screen" width="100%"></td>
  </tr>
</table>

### Miku Theme

> **The signature look.** Solid mint-teal surfaces with crisp deep-teal text, paired with pink highlights on the controls you act on—active workspaces, buttons, and playback controls.
>
> - **Wallpaper:** matching snow-blossom scene so the mint and pink pop (zero reload flash when switching with Light)
> - **Panels:** mint-teal cards with balanced contrast
> - **Accent:** pink on the active workspace marker and Play button
> - **Terminal:** mint-tinted frosted glass with teal graphs

<p align="center">
  <img src="assets/demo/miku/demo.webp" alt="Miku theme demo" width="100%"><br>
  <sub><a href="assets/demo/miku/demo.mp4">Watch MP4</a> · <a href="assets/demo/miku/demo-1080p.mp4">1080p</a></sub>
</p>

<table width="100%">
  <tr>
    <th width="33%">Dashboard</th>
    <th width="33%">Media</th>
    <th width="33%">Performance</th>
  </tr>
  <tr>
    <td><img src="assets/demo/miku/dashboard.png" alt="Miku theme dashboard" width="100%"></td>
    <td><img src="assets/demo/miku/media.png" alt="Miku theme media controls" width="100%"></td>
    <td><img src="assets/demo/miku/performance.png" alt="Miku theme performance panel" width="100%"></td>
  </tr>
  <tr>
    <th>Weather</th>
    <th>Terminal</th>
    <th>Main Screen</th>
  </tr>
  <tr>
    <td><img src="assets/demo/miku/weather.png" alt="Miku theme weather widget" width="100%"></td>
    <td><img src="assets/demo/miku/terminal.png" alt="Miku theme terminal" width="100%"></td>
    <td><img src="assets/demo/miku/main-screen.png" alt="Miku theme main screen" width="100%"></td>
  </tr>
</table>

### Dark Theme

> **Soft, warm, and easy at night.** Deep plum-obsidian panels with pastel rose-pink accents for low-light sessions. Switches smoothly to a glowing lantern wallpaper with rose-tinted terminal visuals.
>
> - **Wallpaper:** glowing lantern and cherry blossoms in pink and lavender
> - **Panels:** near-black plum cards with rose highlights
> - **Accent:** pastel rose on active workspaces, gauges, and Play button
> - **Terminal:** dark frosted glass with rose-white `cava` bars

<p align="center">
  <img src="assets/demo/dark/demo.webp" alt="Dark theme demo" width="100%"><br>
  <sub><a href="assets/demo/dark/demo.mp4">Watch MP4</a> · <a href="assets/demo/dark/demo-1080p.mp4">1080p</a></sub>
</p>

<table width="100%">
  <tr>
    <th width="33%">Dashboard</th>
    <th width="33%">Media</th>
    <th width="33%">Performance</th>
  </tr>
  <tr>
    <td><img src="assets/demo/dark/dashboard.png" alt="Dark theme dashboard" width="100%"></td>
    <td><img src="assets/demo/dark/media.png" alt="Dark theme media controls" width="100%"></td>
    <td><img src="assets/demo/dark/performance.png" alt="Dark theme performance panel" width="100%"></td>
  </tr>
  <tr>
    <th>Weather</th>
    <th>Terminal</th>
    <th>Main Screen</th>
  </tr>
  <tr>
    <td><img src="assets/demo/dark/weather.png" alt="Dark theme weather widget" width="100%"></td>
    <td><img src="assets/demo/dark/terminal.png" alt="Dark theme terminal" width="100%"></td>
    <td><img src="assets/demo/dark/main-screen.png" alt="Dark theme main screen" width="100%"></td>
  </tr>
</table>

---

## Features

- **Three Live Appearances (`Light` · `Miku` · `Dark`)** — One transactional owner (`miku-appearance`) updates Hyprland, Waybar, Quickshell, Rofi, Foot/Kitty, GTK/Files, and pre-loaded MP4 video wallpapers (`QtMultimedia`) without flashing or freezing.
- **Auto-Hiding Left Sidebar (`Super`)** — Sizes dynamically under the 32px Waybar and expands to full height when the top bar is hidden. Includes a clickable profile avatar, `+ Pin` customizable app list, clickable music art, live **Night Light** cycle (`Auto` / `On` / `Off` with filled/blank moon icon), and quick controls.
- **4-Tab Floating Dashboard (`Super + Shift + Return`)** — Translucent, non-intrusive card with **Dashboard** (weather, profile, 12-hour clock, calendar, CPU/RAM/Disk gauges, music + spinning Kuru), **Media**, **Performance**, and **Weather** tabs, plus a left-edge quick-action pill.
- **Right Control Center & Mini Bar (`Super + Ctrl + Space`)** — Full notification and quick-toggle drawer that collapses into a theme-matched floating mini bar with expand, Hyprland/Quickshell reload, spinning Kuru, settings, and session buttons.
- **Slim 32px Top Bar (Waybar)** — Borderless top edge with workspaces, clock, recording/gaming status, **draggable volume slider**, network, and notification bell.
- **Desktop Widgets & Media** — Bottom-layer draggable Weather card (position saved across restarts) and floating MPRIS Music popup.
- **Window Ergonomics** — Click-to-minimize support (`window.minimize`), fast `Alt + Tab` Rofi window switcher, balanced frosted-glass terminal (`0.82`) and app (`0.88`/`0.84`) opacity, and bubble-click UI sound feedback.
- **Safe Recovery** — Automatic pre-restore backups (`~/.local/state/miku/pre-restore-<timestamp>/`), appearance rollback, and runtime health checks.

## Controls

Full shortcut map: [docs/KEYBINDS.md](docs/KEYBINDS.md).

| Shortcut | Action |
| --- | --- |
| Tap `Super` | Toggle left sidebar |
| `Super + Shift + Return` | 4-tab Miku Dashboard |
| `Super + Ctrl + Space` | Right control center / notifications |
| `Super + Space` / `Super + W` | Search and workspace overview |
| `Super + I` / `Super + Ctrl + I` | Miku Settings |
| `Super + Shift + W` | Wallpaper picker (including custom images) |
| `Super + Return` / `Alt + Return` | Terminal |
| `Super + E` | File manager |
| `Super + B` | Browser |
| `Alt + Tab` | Window switcher (Rofi) |
| `Super + H` / `Ctrl + H` or app `-` button | Minimize window |
| `Super + Shift + H` | Restore minimized window |
| `Super + Shift + N` | Cycle Night Light (`Auto` / `On` / `Off`) |
| `Super + L` | Lock screen (`hyprlock`) |
| `Super + Escape` / `Ctrl + Alt + Delete` | Power / session menu |
| `Super + F1` | Keybinding cheat sheet |

## Install

Requires **Arch Linux** with **Hyprland 0.56 or newer**. The step-by-step guide in [docs/INSTALL.md](docs/INSTALL.md) includes verification after every step—read it and [docs/HARDWARE_PROFILE.md](docs/HARDWARE_PROFILE.md) first so you pick the right drivers for your hardware.

```bash
git clone https://github.com/jpm-mendez/miku-hyprland-setup.git
cd miku-hyprland-setup
```

Configure your monitor layout (one, two, or three displays, left to right, using names from `hyprctl monitors`):

```bash
./configure-monitors.py eDP-1                                   # one monitor
./configure-monitors.py DP-1:1920x1080@144 HDMI-A-1             # two (first is primary)
./configure-monitors.py HDMI-A-1 DP-4 HDMI-A-5                  # three (middle is primary)
```

Preview and install:

```bash
./install.sh --dry-run
./install.sh
```

> `:WIDTHxHEIGHT@HZ` is optional, and `--primary NAME` picks the primary screen of two. The script regenerates Hyprland, Waybar, hyprpaper, hyprlock, hypridle, and Quickshell configs from `monitors/`. Always keep a TTY or fallback session available on first login.

## Customization

Most assets and options can be changed directly from the UI or by replacing files below:

| What | File / Location | Notes |
| --- | --- | --- |
| Appearance palettes | `.config/miku/appearance/{light,miku,dark}.json` | Validated by `miku-theme` |
| Profile avatar | `~/.config/miku/avatar/avatar.json` | Click avatar in sidebar or dashboard |
| Music fallback art | `~/.config/miku/music/art.json` | Click music art in sidebar or dashboard |
| Pinned apps | `~/.config/miku/pinned-apps.json` | Click `+ Pin` in sidebar |
| Wallpapers | `.local/share/wallpapers/miku-command-center/` | 1920×1080 (`Super + Shift + W` → custom) |
| Lock screen backdrop | `.config/miku/lockscreen/current-wallpaper/miku-workshop-3569997458.png` | 1920×1080 |
| Lock screen rain art | `.config/miku/lockscreen/mono-rain/background/*.png` | 1672×941 |
| Lock screen avatar | `.config/miku/lockscreen/mono-rain/avatar/miku-avatar-512.png` | 512×512 |
| Sidebar avatar | `.config/quickshell/miku/sidebar/assets/art/` | 720×720 |
| User avatar | `.local/share/miku/avatar.png` | 512×512 |
| Fastfetch art | `.config/fastfetch/assets/` | See each file |

> **Artwork notice:** Third-party character artwork is not covered by this repository's MIT license. See [ART_CREDITS.md](ART_CREDITS.md). `tests/lockscreen.py` pins checksums for three lock screen images—update them if you swap those.

## Documentation

| Guide | Description |
| --- | --- |
| [Installation](docs/INSTALL.md) | Step-by-step setup, packages, GPU notes, troubleshooting, and rollback |
| [Keybinds](docs/KEYBINDS.md) | Complete keyboard and mouse shortcut reference |
| [Customization](docs/CUSTOMIZATION.md) | Themes, profiles, wallpapers, weather, and panels |
| [Architecture](docs/ARCHITECTURE.md) | Service boundaries, IPC, and state ownership |
| [Hardware Profile](docs/HARDWARE_PROFILE.md) | Monitor layout and host adaptation guide |
| [Recovery](docs/RECOVERY.md) | Backups, rollback, and repair tools |
| [Current Status](docs/CURRENT_STATUS.md) | Current setup summary |
| [Third-Party Notices](THIRD_PARTY_NOTICES.md) | Upstream software and license notices |
