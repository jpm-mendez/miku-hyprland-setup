<p align="center"><img src="assets/banner.gif" alt="Miku Desktop v1: Arch Linux, Hyprland, Light, Miku and Dark themes" width="100%"></p>

# Miku Desktop

A Hatsune Miku themed Arch Linux + Hyprland desktop: teal and pink, with a custom
sidebar, dashboard, rain lock screen, Light/Miku/Dark appearances and recovery tools.

## Desktop demonstrations

Choose a theme to preview. Each theme has a full-width desktop capture you can select to open its video in GitHub's player, followed by screenshots of the dashboard, media controls, performance panel, terminal and weather widget.

**Themes:** [Miku](#miku-theme) · [Light](#light-theme) · [Dark](#dark-theme)

### Miku theme

The signature teal look, with pink highlights across the desktop and shell.

<a href="assets/demo/miku/demo.mp4"><img src="assets/demo/miku/main-screen.png" alt="Miku theme desktop — select to play the full-size video demo" width="100%"></a>

[▶ Open the full-size Miku video demo](assets/demo/miku/demo.mp4)

| Dashboard | Media controls |
| --- | --- |
| <img src="assets/demo/miku/dashboard.png" alt="Miku theme dashboard" width="100%"> | <img src="assets/demo/miku/media.png" alt="Miku theme media controls" width="100%"> |
| Performance | Terminal |
| <img src="assets/demo/miku/performance.png" alt="Miku theme performance panel" width="100%"> | <img src="assets/demo/miku/terminal.png" alt="Miku theme terminal" width="100%"> |

| Weather |
| --- |
| <img src="assets/demo/miku/weather.png" alt="Miku theme weather widget" width="100%"> |

### Light theme

A bright, airy palette with pale surfaces and icy teal accents.

<a href="assets/demo/light/demo.mp4"><img src="assets/demo/light/main-screen.png" alt="Light theme desktop — select to play the full-size video demo" width="100%"></a>

[▶ Open the full-size Light video demo](assets/demo/light/demo.mp4)

| Dashboard | Media controls |
| --- | --- |
| <img src="assets/demo/light/dashboard.png" alt="Light theme dashboard" width="100%"> | <img src="assets/demo/light/media.png" alt="Light theme media controls" width="100%"> |
| Performance | Terminal |
| <img src="assets/demo/light/performance.png" alt="Light theme performance panel" width="100%"> | <img src="assets/demo/light/terminal.png" alt="Light theme terminal" width="100%"> |

| Weather |
| --- |
| <img src="assets/demo/light/weather.png" alt="Light theme weather widget" width="100%"> |

### Dark theme

A deep plum desktop with rose accents for a softer low-light look.

<a href="assets/demo/dark/demo.mp4"><img src="assets/demo/dark/main-screen.png" alt="Dark theme desktop — select to play the full-size video demo" width="100%"></a>

[▶ Open the full-size Dark video demo](assets/demo/dark/demo.mp4)

| Dashboard | Media controls |
| --- | --- |
| <img src="assets/demo/dark/dashboard.png" alt="Dark theme dashboard" width="100%"> | <img src="assets/demo/dark/media.png" alt="Dark theme media controls" width="100%"> |
| Performance | Terminal |
| <img src="assets/demo/dark/performance.png" alt="Dark theme performance panel" width="100%"> | <img src="assets/demo/dark/terminal.png" alt="Dark theme terminal" width="100%"> |

| Weather |
| --- |
| <img src="assets/demo/dark/weather.png" alt="Dark theme weather widget" width="100%"> |

> **Status: untested adaptation.** The files have only been checked for syntax.
> The test scripts have not been run, and nobody has logged into this desktop yet.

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
