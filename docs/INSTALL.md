# Installation

Miku Desktop targets **Arch Linux** with **Hyprland 0.56 or newer** (it uses Hyprland's native Lua configuration). It was built on a three-monitor workstation, so the guide below includes the steps that adapt it to one, two or three screens.

> **Read this first.** This is an untested adaptation: nobody has finished an install on a fresh machine yet. Treat the first run as a trial. Keep another session or a TTY available, and note where your backups go (step 6).

Nothing here changes your display manager, your drivers or any system file. The installer only writes inside your home directory. Packages are installed by you, with `pacman` and one AUR helper, in steps 2 to 4.

## 0. Check the basics

| Need | How to check | Expected |
| --- | --- | --- |
| Arch Linux on x86_64 | `uname -m && grep ^ID= /etc/os-release` | `x86_64` and `ID=arch` |
| Working `sudo` | `sudo -v` | no error |
| A way back in if Hyprland fails | another desktop session, or a TTY on `Ctrl+Alt+F3` | you can log in there |
| Internet | `curl -sI https://archlinux.org \| head -n 1` | `HTTP/2 200` |

## 1. Update the whole system

```bash
sudo pacman -Syu
```

Reboot if the kernel or graphics drivers were updated. Never run `pacman -Sy` on its own and then install a single package: that is a partial upgrade and can break Arch. The installer's helper downloader also needs a freshly synced package database, so this step matters.

## 2. Install the packages

```bash
git clone https://github.com/jpm-mendez/miku-hyprland-setup.git
cd miku-hyprland-setup

grep -vE '^\s*(#|$)' packages/pacman.txt | grep -vx quickshell | sudo pacman -S --needed -
```

`packages/pacman.txt` lists everything the desktop uses. The command above installs it except `quickshell`, which step 4 replaces and the installer provides on its own (see "What the installer does"). `--needed` skips what you already have. If `pacman` reports an unknown package name, stop and open an issue: the names have not been checked against a live Arch system yet.

Then check the Hyprland version:

```bash
pacman -Q hyprland        # 0.56.0 or newer
```

## 3. Graphics driver

Install the driver for your GPU. This is not covered by `packages/pacman.txt`, and `packages/hardware-mani.txt` is the author's own machine, so do not install it as it is.

| GPU | Packages |
| --- | --- |
| Intel | `mesa vulkan-intel` |
| AMD | `mesa vulkan-radeon` |
| NVIDIA | `nvidia-open nvidia-utils libva-nvidia-driver` (for the stock `linux` kernel; use `nvidia-open-dkms` and your kernel's headers for other kernels) |

On NVIDIA, check that kernel modesetting is on after a reboot:

```bash
cat /sys/module/nvidia_drm/parameters/modeset     # should print Y
```

If it prints `N`, add `nvidia_drm.modeset=1` to your kernel command line.

## 4. Install `caelestia-shell` from the AUR

The dashboard, media and performance panels use components from the `caelestia-shell` AUR package. Without it those panels do not appear. If you have no AUR helper yet:

```bash
sudo pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay-bin.git ~/yay-bin
(cd ~/yay-bin && makepkg -si)
```

Then:

```bash
yay -S caelestia-shell
```

Read the PKGBUILD when `yay` offers it. The package depends on `quickshell-git`, so `yay` may ask to replace `quickshell`; answer yes. Check the result:

```bash
ls /etc/xdg/quickshell/caelestia     # the folder must exist
```

## 5. Set up your monitors

Find your monitor names, written exactly as Hyprland spells them (`DP-1`, `HDMI-A-1`, `eDP-1`).

- **From a running Hyprland session** (a fresh Hyprland install works):

  ```bash
  hyprctl monitors | grep '^Monitor'
  ```

- **From a TTY or any other session:** the connected outputs are in `/sys/class/drm`. The name is everything after `cardN-`:

  ```bash
  for s in /sys/class/drm/card*-*/status; do
    [ "$(cat "$s")" = connected ] && basename "$(dirname "$s")"
  done
  ```

  `card1-DP-1` means the monitor is `DP-1`.

Run the script from the repository folder, listing the monitors **left to right**:

```bash
./configure-monitors.py eDP-1                                  # one screen
./configure-monitors.py DP-1:1920x1080@144 HDMI-A-1            # two, the first is primary
./configure-monitors.py HDMI-A-1 DP-4 HDMI-A-5                 # three, the middle is primary
```

The `:WIDTHxHEIGHT@HZ` part is optional, and `--primary NAME` picks the main screen of two. The script rewrites these files **inside your clone**, so `git status` will show them as modified:

`.config/hypr/{hyprland.lua,hyprlock.conf,hypridle.conf,hyprpaper.conf}`, `.config/waybar/{config.jsonc,style.css}`, `.config/quickshell/miku/{shell.qml,music/shell.qml}`

Make lasting edits in the templates under `monitors/`, because the script overwrites those files each time. If you change monitors later, run the script again and then `./install.sh`.

## 6. Preview, then install

```bash
./install.sh --dry-run
```

This prints the plan and writes nothing. Two lines in it describe the author's setup and can be ignored: `session: PlasmaLogin -> Hyprland` (any login screen works, see step 7) and "This profile assumes three 1920x1080 displays" (step 5 handled that).

```bash
./install.sh
```

Options:

| Option | Effect |
| --- | --- |
| `--dry-run` | Print the exact scope and perform no writes |
| `--config-only` | Restore source configuration without helper downloads or Flatpaks |
| `--skip-deps` | Do not install user-local helper packages |
| `--with-flatpaks` | Install missing apps from the optional personal list |

### What the installer does

1. **Backs up** every file it is about to replace into `~/.local/state/miku/pre-restore-YYYYMMDD-HHMMSS/`.
2. **Copies the configuration** with `rsync -a` into `~/.config/` for `btop cava fastfetch foot hypr kitty miku quickshell rofi swayosd systemd waybar xdg-desktop-portal`, and replaces `~/.config/starship.toml`. Files already in those folders that are not in the repository are left alone.
3. **Copies** the `miku-*` commands to `~/.local/bin/`, plus desktop entries and wallpapers to `~/.local/share/`, and sets your account picture (`~/.face` and `~/.face.icon`).
4. **Downloads helpers** (unless you used `--skip-deps` or `--config-only`): `swayosd satty wf-recorder hyprsunset quickshell fish foot starship eza zoxide direnv translate-shell` are unpacked from the Arch packages into `~/.local/opt/miku-pkgs/`, and the end-4 interface source is fetched at a fixed revision into `~/.local/share/miku/upstream/end4/`. These need `git`, `curl` and `bsdtar` (from `libarchive`).
5. **Masks `swaync`** with a link to `/dev/null` so it cannot start next to Miku's notification service.

If a download fails, fix the cause (usually step 1) and run `./install.sh` again. Running it twice is safe, but it makes a second backup folder that already contains Miku's files. **The oldest `pre-restore-*` folder is the one that holds your original setup.**

## 7. Log in

Log out, then pick the session at your login screen. The plain Hyprland entry is the right one:

- **GDM:** click your name, then the gear at the bottom right, then choose **Hyprland**.
- **SDDM / PlasmaLogin:** use the session menu on the login screen.
- **From a TTY:** run `start-hyprland`.

If you see two Hyprland entries, choose the one **without** "uwsm" in its name. Miku does not need a UWSM-managed session. The `uwsm` command is still used inside the desktop for application scopes, which is why it is in the package list.

If no Hyprland entry shows up, check `ls /usr/share/wayland-sessions/` and `command -v start-hyprland`.

## 8. Check that it works

Open a terminal in Hyprland and run:

```bash
hyprctl instances -j | jq length      # 1
miku-runtime-health ready
miku-runtime-health polkit
systemctl --user --failed             # should list 0 units
miku-appearance status
```

The expected state is one Hyprland instance, one systemd-owned polkit agent, no failed user units and a Light/Dark status that matches the theme you see. Switch themes with `miku-appearance light`, `miku-appearance miku` or `miku-appearance dark`.

## If something goes wrong

| Symptom | Likely cause and fix |
| --- | --- |
| Back at the login screen right after logging in | From a TTY run `start-hyprland` and read the error. Logs are in `$XDG_RUNTIME_DIR/hypr/`. |
| Red error bar or config errors | Hyprland older than 0.56. Run `pacman -Q hyprland` and update. |
| Blank screen or no bar on one monitor | The monitor names in step 5 are wrong. Re-run `./configure-monitors.py` and `./install.sh`. |
| No dashboard, media or performance panels | `caelestia-shell` is missing (step 4): `ls /etc/xdg/quickshell/caelestia`. |
| "Could not resolve the Arch package URL" | The package database is stale or a package name changed. Run `sudo pacman -Syu`, then `~/.local/bin/miku-install-deps`. |
| Two notification pop-ups, or none | Check `systemctl --user status swaync` says masked. See [Recovery](RECOVERY.md). |
| No password prompts for admin actions | Run `miku-runtime-health polkit`. |
| NVIDIA flicker or a black screen | Check the `modeset` value in step 3. |

## Roll back or remove

Nothing outside your home folder was changed, so your old desktop is one login-screen choice away. To restore a file or folder you had before, copy it back from the oldest backup:

```bash
ls -1d ~/.local/state/miku/pre-restore-*
cp -a ~/.local/state/miku/pre-restore-OLDEST/.config/hypr/. ~/.config/hypr/
```

To remove the downloaded helpers:

```bash
rm -rf ~/.local/opt/miku-pkgs ~/.local/share/miku/upstream
```

The installer only backs up files that already existed. Files it created from nothing, such as the `~/.local/bin/miku-*` commands and `~/.config/miku`, stay until you delete them. See [Recovery](RECOVERY.md) for the scoped repairs.

## Recovery install

For a local checkout that already has its dependencies:

```bash
./install.sh --config-only
./tests/recovery-smoke.sh
```

The smoke test uses an isolated temporary home and does not touch the live desktop.
