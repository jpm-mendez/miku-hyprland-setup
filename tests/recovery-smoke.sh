#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox="$(mktemp -d -t miku-recovery-XXXXXX)"
trap 'gio trash "$sandbox" >/dev/null 2>&1 || true' EXIT
test_home="$sandbox/home"
mkdir -p "$test_home"

# A dry run must describe the real plain-session scope without touching HOME.
dry_home="$sandbox/dry-home"
dry_output="$(HOME="$dry_home" XDG_CONFIG_HOME="$dry_home/.config" \
  XDG_STATE_HOME="$dry_home/.local/state" "$repo_root/install.sh" --dry-run --config-only)"
[[ ! -e "$dry_home" ]]
[[ "$dry_output" == *'PlasmaLogin -> Hyprland'* ]]
[[ "$dry_output" != *'nwg-dock'* && "$dry_output" != *'nwg-drawer'* ]]
mkdir -p "$test_home/.config/systemd/user"
printf 'unrelated user service\n' > "$test_home/.config/systemd/user/unrelated.service"
printf 'old Miku unit\n' > "$test_home/.config/systemd/user/miku-automount.service"
mkdir -p "$test_home/.config/quickshell/miku/weather" "$test_home/.local/bin"
printf 'obsolete weather surface\n' > "$test_home/.config/quickshell/miku/weather/shell.qml"
printf 'obsolete weather launcher\n' > "$test_home/.local/bin/miku-weather-popup"

HOME="$test_home" \
XDG_CONFIG_HOME="$test_home/.config" \
XDG_STATE_HOME="$test_home/.local/state" \
  "$repo_root/install.sh" --config-only >/dev/null

required=(
  '.config/hypr/hyprland.lua'
  '.local/bin/miku-wallpaper-menu'
  '.local/bin/miku-wallpaper-engine'
  '.local/bin/miku-profile'
  '.local/bin/miku-shell'
  '.local/bin/miku-preferences'
  '.local/bin/miku-surface-data'
  '.local/bin/miku-motion'
  '.local/bin/miku-appearance'
  '.config/miku/appearance/light.json'
  '.config/miku/appearance/miku.json'
  '.config/miku/appearance/dark.json'
  '.config/miku/motion.json'
  '.config/quickshell/miku/shell.qml'
  '.config/quickshell/miku/Appearance.qml'
  '.config/quickshell/miku/sidebar/Appearance.qml'
  '.config/quickshell/miku/music/Appearance.qml'
  '.local/share/applications/miku-studio.desktop'
  '.local/bin/miku-profile-menu'
  '.local/bin/miku-runtime-start'
  '.local/bin/miku-arch-workspace'
  '.local/bin/miku-arch-system-shell'
  '.local/bin/miku-scratch-shell'
  '.local/bin/miku-terminal'
  '.local/bin/miku-caelestia-settings'
  '.local/bin/miku-end4-notifications'
  '.local/bin/miku-wallpaper-select'
  '.local/bin/miku-weather'
  '.config/btop/miku-arch.conf'
  '.config/cava/miku-arch.conf'
  '.config/fastfetch/miku-arch.jsonc'
  '.config/fastfetch/assets/miku-thumbs-up.png'
  '.config/foot/foot.ini'
  '.config/starship.toml'
  '.config/miku/weather.example.json'
  '.config/rofi/shared.rasi'
  '.config/rofi/miku.rasi'
  '.config/rofi/window.rasi'
  '.config/rofi/run.rasi'
  '.config/rofi/clipboard.rasi'
  '.config/rofi/audio.rasi'
  '.config/rofi/list.rasi'
  '.config/rofi/session.rasi'
  '.config/rofi/confirm.rasi'
  '.config/rofi/wallpaper.rasi'
  '.config/rofi/overview.rasi'
  '.config/waybar/config.jsonc'
  '.local/bin/miku-backup'
  '.local/bin/miku-workspace-capture'
  '.local/bin/miku-waybar-refresh'
  '.local/bin/miku-state'
  '.local/bin/miku-theme'
  '.config/miku/theme/current/tokens.json'
  '.config/miku/theme/current/appearance.json'
  '.config/miku/theme/current/waybar.css'
  '.config/miku/theme/current/swayosd.css'
  '.config/miku/theme/current/rofi.rasi'
  '.config/miku/theme/current/kitty.conf'
  '.config/miku/theme/current/foot.ini'
  '.config/miku/theme/current/hyprland.colors'
  '.local/bin/miku-runtime-health'
  '.config/miku/wallpapers/miku-mono-rain/render/miku-mono-rain.gif'
  '.local/share/wallpapers/miku-command-center/v2/selected.png'
)

for relative in "${required[@]}"; do
  [[ -s "$test_home/$relative" ]] || { printf 'missing restored file: %s\n' "$relative" >&2; exit 1; }
done
[[ -x "$test_home/.local/bin/miku-backup" ]]
for command in miku-workspace-capture miku-waybar-refresh miku-state miku-theme miku-appearance miku-wallpaper-menu miku-wallpaper-engine miku-wallpaper-select miku-profile miku-profile-menu miku-runtime-start miku-arch-workspace miku-arch-system-shell miku-scratch-shell miku-terminal miku-weather miku-caelestia-settings miku-end4-notifications; do
  [[ -x "$test_home/.local/bin/$command" ]]
  cmp -s "$repo_root/.local/bin/$command" "$test_home/.local/bin/$command"
done
while IFS= read -r unit; do
  cmp -s "$repo_root/.config/systemd/user/$unit" "$test_home/.config/systemd/user/$unit"
done < "$repo_root/packages/miku-user-units.txt"
[[ "$(cat "$test_home/.config/systemd/user/unrelated.service")" == 'unrelated user service' ]]
old_units=("$test_home"/.local/state/miku/pre-restore-*/.config/systemd/user/miku-automount.service)
[[ ${#old_units[@]} == 1 && "$(cat "${old_units[0]}")" == 'old Miku unit' ]]
cmp -s "$repo_root/.config/hypr/hyprland.lua" "$test_home/.config/hypr/hyprland.lua"
[[ "$(cat "$test_home/.config/miku/backup-repo")" == "$repo_root" ]]
[[ ! -e "$test_home/.local/bin/nwg-dock-hyprland-miku" ]]
[[ ! -e "$test_home/.config/nwg-dock-hyprland" ]]
[[ ! -e "$test_home/.config/nwg-drawer" ]]
[[ ! -e "$test_home/.config/quickshell/miku/weather" ]]
[[ ! -e "$test_home/.local/bin/miku-weather-popup" ]]
[[ ! -e "$test_home/.config/swaync" ]]
[[ ! -e "$test_home/.config/systemd/user/swaync.service.d" ]]
[[ -L "$test_home/.config/systemd/user/swaync.service" ]]
[[ "$(readlink "$test_home/.config/systemd/user/swaync.service")" == /dev/null ]]
[[ ! -e "$test_home/.local/bin/miku-dashboard" ]]

HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  "$test_home/.local/bin/miku-theme" --default --no-reload >/dev/null
[[ -s "$test_home/.config/miku/appearance/current.json" ]]

if command -v Hyprland >/dev/null 2>&1; then
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
    Hyprland --verify-config --config "$test_home/.config/hypr/hyprland.lua" >/dev/null
else
  printf 'Hyprland config verification skipped: Hyprland is not installed on this host.\n' >&2
fi
printf 'Recovery smoke test passed in isolated home: %s\n' "$test_home"
