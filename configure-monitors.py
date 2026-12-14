#!/usr/bin/env python3
"""Set up the desktop for one, two or three monitors.

Run before ./install.sh. List the monitors from left to right, using the names
shown by `hyprctl monitors`. A mode is optional.

  ./configure-monitors.py eDP-1
  ./configure-monitors.py DP-1:1920x1080@144 HDMI-A-1 --primary DP-1
  ./configure-monitors.py HDMI-A-1 DP-4 HDMI-A-5
"""
import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent
TEMPLATES = ROOT / "monitors"
WALLPAPER = "~/.local/share/wallpapers/miku-command-center/v2/selected.png"


def parse(value):
    name, _, mode = value.partition(":")
    if not re.fullmatch(r"[A-Za-z0-9-]+", name):
        raise SystemExit(f"Invalid monitor name: {name!r}")
    if mode and not re.fullmatch(r"\d+x\d+(@\d+(\.\d+)?)?", mode):
        raise SystemExit(f"Invalid mode: {mode!r} (example: 1920x1080@60)")
    return name, mode or "preferred"


def render(template, target, values):
    text = (TEMPLATES / template).read_text()
    for key, value in values.items():
        text = text.replace(f"@{key}@", value)
    (ROOT / target).write_text(text)


def hyprland_block(monitors, primary):
    names = [name for name, _ in monitors]
    lines = ["-- Written by configure-monitors.py (left to right)."]
    for index, (name, mode) in enumerate(monitors):
        position = "0x0" if index == 0 else "auto-right"
        lines.append(f'hl.monitor({{ output = "{name}", mode = "{mode}", position = "{position}", scale = 1 }})')
    lines.append('hl.monitor({ output = "", mode = "preferred", position = "auto-right", scale = 1 })')
    lines.append("")
    if len(names) == 3:
        owners = [names[i] for i in (0, 1, 2, 0, 1, 2, 0, 1, 2, 1)]
    else:
        order = [primary] + [name for name in names if name != primary]
        owners = [order[i % len(order)] for i in range(10)]
    seen = set()
    for workspace, owner in enumerate(owners, 1):
        default = "" if owner in seen else " default = true,"
        seen.add(owner)
        lines.append(f'hl.workspace_rule({{ workspace = "{workspace}", monitor = "{owner}",{default} persistent = true }})')
    return "\n".join(lines) + "\n"


def waybar(monitors, primary):
    left, centre, right = json.loads((TEMPLATES / "waybar.json.in").read_text())
    names = [name for name, _ in monitors]
    centre["output"] = primary
    if len(names) == 3:
        left["output"], right["output"] = names[0], names[2]
        return [left, centre, right]
    if len(names) == 2:
        right["output"] = next(name for name in names if name != primary)
        return [centre, right]
    # One screen: move the tray and notifications onto the only bar.
    for key in ("group/status", "tray", "custom/notifications"):
        centre[key] = right[key]
    centre["modules-right"] = centre["modules-right"] + ["group/status"]
    return [centre]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("monitors", nargs="+", metavar="NAME[:MODE]")
    parser.add_argument("--primary", help="default: the middle of three, otherwise the first")
    args = parser.parse_args()
    if len(args.monitors) > 3:
        raise SystemExit("Up to three monitors are supported.")
    monitors = [parse(value) for value in args.monitors]
    names = [name for name, _ in monitors]
    if len(set(names)) != len(names):
        raise SystemExit("Each monitor name must be different.")
    primary = args.primary or (names[1] if len(names) == 3 else names[0])
    if primary not in names:
        raise SystemExit(f"--primary must be one of: {', '.join(names)}")
    if len(names) == 3 and primary != names[1]:
        raise SystemExit("With three monitors the middle one is the primary.")
    side = next((name for name in names if name != primary), primary)

    render("hyprland.lua.in", ".config/hypr/hyprland.lua", {"MONITORS": hyprland_block(monitors, primary)})
    backgrounds = "".join(
        f"background {{\n    monitor = {name}\n    path = $backdrop\n    blur_passes = 0\n"
        "    noise = 0.006\n    brightness = 0.90\n    zindex = -2\n}\n"
        for name in names)
    render("hyprlock.conf.in", ".config/hypr/hyprlock.conf", {"BACKGROUNDS": backgrounds, "PRIMARY": primary})
    sleep = " && ".join(
        f"""hyprctl dispatch 'hl.dsp.dpms({{action = "disable", monitor = "{name}"}})'""" for name in names)
    render("hypridle.conf.in", ".config/hypr/hypridle.conf", {"SLEEP": f"pidof hyprlock && {sleep}"})
    paper = "".join(
        f"wallpaper {{\n    monitor = {name}\n    path = {WALLPAPER}\n    fit_mode = cover\n}}\n\n" for name in names)
    (ROOT / ".config/hypr/hyprpaper.conf").write_text(paper + "splash = false\nipc = true\n")
    (ROOT / ".config/waybar/config.jsonc").write_text(json.dumps(waybar(monitors, primary), indent=2) + "\n")
    render("waybar-style.css.in", ".config/waybar/style.css", {"PRIMARY": primary})
    render("shell.qml.in", ".config/quickshell/miku/shell.qml", {"PRIMARY": primary, "SIDE": side})
    render("music-shell.qml.in", ".config/quickshell/miku/music/shell.qml", {"PRIMARY": primary})
    print(f"Configured {len(names)} monitor(s): {', '.join(names)} (primary: {primary}).")
    print("Now run ./install.sh --dry-run")


if __name__ == "__main__":
    main()
