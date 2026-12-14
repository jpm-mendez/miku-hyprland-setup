# Miku Caelestia visual overlays

This directory contains Miku's small integration overlay for the upstream
[Caelestia shell](https://github.com/caelestia-dots/shell). The dashboard,
media, performance, workspace components, and their supporting QML are loaded
from the installed `caelestia-shell` package. They remain GPL-3.0-only and
copyright their upstream contributors.

Miku supplies only the transient window lifecycle and a derived colour cache.
The dashboard, audio and session surfaces each exit when closed. The audio
surface is a transient PipeWire client. Session buttons call
`miku-session-action`, which retains Miku's confirmations and delegates to
Hyprlock, Hyprland or systemd. These overlays do not replace Miku's
notification, appearance, wallpaper, lock, audio-backend or session owners.
