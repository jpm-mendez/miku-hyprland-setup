<p align="center"><img src="assets/banner.gif" alt="Miku Desktop v1: Arch Linux, Hyprland, Light, Miku and Dark themes" width="100%"></p>

# Miku Desktop

A Hatsune Miku themed Arch Linux + Hyprland desktop: teal and pink, with a custom
sidebar, dashboard, rain lock screen, Light/Miku/Dark appearances and recovery tools.

> **Status: untested adaptation.** The files have only been checked for syntax.
> The test scripts have not been run, and nobody has logged into this desktop yet.

## Desktop demonstrations

Three appearances share one layout: a top bar with ten workspaces, a clock and system tray, a floating music card, a right-hand quick-action rail, and a dashboard with Dashboard, Media, Performance and Weather tabs. Only the colours, panels and wallpaper change. Each demo plays by itself, with screenshots of every panel below it.

**Themes:** [Light](#light-theme) · [Miku](#miku-theme) · [Dark](#dark-theme)

### Light theme

**Bright, airy and calm.** Pale frosted-glass panels float over the snow-blossom wallpaper, with icy teal on the workspace pills, progress rings and buttons. It is the easiest theme on the eyes in daylight.

- **Wallpaper:** snow and cherry blossoms, with Miku peeking from behind a folding fan
- **Panels:** translucent white glass with soft shadows
- **Accent:** icy teal on the active workspace, rings, charts and the Play button
- **Terminal:** light glass with teal btop graphs and the Miku fastfetch art

<p align="center"><img src="assets/demo/light/demo.webp" alt="Light theme demo: the desktop, sidebar, dashboard and widgets" width="100%"></p>
<p align="center"><sub>Plays automatically. <a href="https://github.com/user-attachments/assets/e38e9447-46c0-4b6d-bc21-3679336392ca">Watch with sound</a> · <a href="assets/demo/light/demo-1080p.mp4">Download 1080p</a></sub></p>

| **Dashboard**: calendar, weather, host card and music | **Media**: player controls and music popup |
| --- | --- |
| <img src="assets/demo/light/dashboard.png" alt="Light theme dashboard" width="100%"> | <img src="assets/demo/light/media.png" alt="Light theme media controls" width="100%"> |
| **Performance**: CPU, memory and storage rings, load and network | **Weather**: hourly forecast with rain chance |
| <img src="assets/demo/light/performance.png" alt="Light theme performance panel" width="100%"> | <img src="assets/demo/light/weather.png" alt="Light theme weather widget" width="100%"> |

| **Terminal**: btop, fastfetch with the Miku art, and the cava visualizer |
| --- |
| <img src="assets/demo/light/terminal.png" alt="Light theme terminal" width="100%"> |

### Miku theme

**The signature look.** Solid mint panels with deep teal text, and hot pink saved for the things you act on: the active workspace and the Play button. The same snow-blossom wallpaper keeps the colours vivid.

- **Wallpaper:** the same snow-blossom scene as Light, so the mint stands out
- **Panels:** solid mint-teal cards instead of glass
- **Accent:** pink on the active workspace marker and the Play button
- **Terminal:** mint-tinted glass with teal graphs

<p align="center"><img src="assets/demo/miku/demo.webp" alt="Miku theme demo: the desktop, sidebar, dashboard and widgets" width="100%"></p>
<p align="center"><sub>Plays automatically. <a href="https://github.com/user-attachments/assets/9bc8ad10-18dc-4326-bb17-7842ec71b5df">Watch with sound</a> · <a href="assets/demo/miku/demo-1080p.mp4">Download 1080p</a></sub></p>

| **Dashboard**: calendar, weather, host card and music | **Media**: player controls and music popup |
| --- | --- |
| <img src="assets/demo/miku/dashboard.png" alt="Miku theme dashboard" width="100%"> | <img src="assets/demo/miku/media.png" alt="Miku theme media controls" width="100%"> |
| **Performance**: CPU, memory and storage rings, load and network | **Weather**: hourly forecast with rain chance |
| <img src="assets/demo/miku/performance.png" alt="Miku theme performance panel" width="100%"> | <img src="assets/demo/miku/weather.png" alt="Miku theme weather widget" width="100%"> |

| **Terminal**: btop, fastfetch with the Miku art, and the cava visualizer |
| --- |
| <img src="assets/demo/miku/terminal.png" alt="Miku theme terminal" width="100%"> |

### Dark theme

**Soft, warm and easy at night.** Deep plum panels with rose accents for low-light use. The wallpaper changes to a glowing lantern among pink blossoms, and the terminal graphs turn rose-white.

- **Wallpaper:** a glowing lantern and cherry blossoms in pink and lavender
- **Panels:** near-black plum cards with rose highlights
- **Accent:** rose on the active workspace, rings and the Play button
- **Terminal:** dark glass with rose-white cava bars

<p align="center"><img src="assets/demo/dark/demo.webp" alt="Dark theme demo: the desktop, sidebar, dashboard and widgets" width="100%"></p>
<p align="center"><sub>Plays automatically. <a href="https://github.com/user-attachments/assets/5e3e59d5-fcde-4756-9877-db6708623057">Watch with sound</a> · <a href="assets/demo/dark/demo-1080p.mp4">Download 1080p</a></sub></p>

| **Dashboard**: calendar, weather, host card and music | **Media**: player controls and music popup |
| --- | --- |
| <img src="assets/demo/dark/dashboard.png" alt="Dark theme dashboard" width="100%"> | <img src="assets/demo/dark/media.png" alt="Dark theme media controls" width="100%"> |
| **Performance**: CPU, memory and storage rings, load and network | **Weather**: hourly forecast with rain chance |
| <img src="assets/demo/dark/performance.png" alt="Dark theme performance panel" width="100%"> | <img src="assets/demo/dark/weather.png" alt="Dark theme weather widget" width="100%"> |

| **Terminal**: btop, fastfetch with the Miku art, and the cava visualizer |
| --- |
| <img src="assets/demo/dark/terminal.png" alt="Dark theme terminal" width="100%"> |

## Art

The character pictures are fan art by other people, not covered by this repo's MIT license. See
[ART_CREDITS.md](ART_CREDITS.md). To use your own, replace a file below, keeping its name and size.

| What | File | Size |
| --- | --- | --- |
| Wallpapers | `.local/share/wallpapers/miku-command-center/{left,center,right}.png` | 1920×1080 |
| Animated wallpapers | `.local/share/wallpapers/miku-command-center/animated/*.webp` | 1920×1080 |
| Selected wallpaper | `.local/share/wallpapers/miku-command-center/v2/selected.png` | 1920×1080 |
| Lock screen backdrop | `.config/miku/lockscreen/current-wallpaper/miku-workshop-3569997458.png` | 1920×1080 |
| Lock screen rain art | `.config/miku/lockscreen/mono-rain/background/*.png` | 1672×941 |
| Lock screen avatar | `.config/miku/lockscreen/mono-rain/avatar/miku-avatar-512.png` | 512×512 |
| Sidebar avatar | `.config/quickshell/miku/sidebar/assets/art/` | 720×720 |
| User avatar | `.local/share/miku/avatar.png` | 512×512 |
| Fastfetch art | `.config/fastfetch/assets/` | see each file |

`tests/lockscreen.py` pins checksums for three lock screen images. Update them if you swap those.

## Install

You need Arch Linux with Hyprland. Read [docs/INSTALL.md](docs/INSTALL.md) and
[docs/HARDWARE_PROFILE.md](docs/HARDWARE_PROFILE.md) first: the packages assume the original
author's NVIDIA graphics.

```bash
git clone https://github.com/jpm-mendez/miku-hyprland-setup.git
cd miku-hyprland-setup
```

Set up your monitors first (one, two or three). List them from left to right, with the names
from `hyprctl monitors`:

```bash
./configure-monitors.py eDP-1                                   # one
./configure-monitors.py DP-1:1920x1080@144 HDMI-A-1             # two, the first is primary
./configure-monitors.py HDMI-A-1 DP-4 HDMI-A-5                  # three, the middle is primary
```

The `:WIDTHxHEIGHT@HZ` part is optional, and `--primary NAME` picks the main screen of two.
The script rewrites the Hyprland, Waybar, hyprpaper, hyprlock, hypridle and Quickshell files from
the templates in `monitors/`, so make lasting edits to those files in the templates. The Simple
wallpaper mode shows `v2/selected.png` on every screen. Animated and Static modes use the
`center` image on one monitor, `left` and `center` on two, and all three on three. Then run `./install.sh --dry-run` to preview
and `./install.sh` to install. Keep a second desktop or a TTY available in case it does not start.

## Docs

[Keybinds](docs/KEYBINDS.md) · [Customization](docs/CUSTOMIZATION.md) ·
[Architecture](docs/ARCHITECTURE.md) · [Recovery](docs/RECOVERY.md) ·
[Third-party notices](THIRD_PARTY_NOTICES.md)
