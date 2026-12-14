#!/usr/bin/env python3
"""Contracts for the transient Caelestia/end-4 UI integration."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
END4_REVISION = "2f0c8bf42b803f4d597572f2a014d4e78d7d9f26"
SHAPES_REVISION = "e31ec4cb4ebf6a46b267f5c42eabf6874916fa16"


class UpstreamUiContracts(unittest.TestCase):
    def test_entrypoints_replace_only_the_selected_presentations(self):
        hyprland = (ROOT / ".config/hypr/hyprland.lua").read_text()
        sidebar = (ROOT / ".config/quickshell/miku/sidebar/shell.qml").read_text()

        self.assertIn('bindSuper("SHIFT + RETURN", hl.dsp.exec_cmd("~/.local/bin/miku-caelestia-dashboard")', hyprland)
        self.assertIn('bindSuper("SPACE", hl.dsp.exec_cmd("~/.local/bin/miku-end4-overview")', hyprland)
        self.assertIn('bindSuper("W", hl.dsp.exec_cmd("~/.local/bin/miku-end4-overview")', hyprland)
        self.assertIn('bindSuper("I", hl.dsp.exec_cmd("~/.local/bin/miku-caelestia-settings")', hyprland)
        self.assertIn('hl.bind("ALT + TAB", hl.dsp.exec_cmd("~/.local/bin/miku-end4-overview")', hyprland)
        self.assertIn('hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("~/.local/bin/miku-end4-overview")', hyprland)
        self.assertIn('"music.open": [bin + "miku-caelestia-dashboard", "media"]', sidebar)
        self.assertIn('"weather.open": [bin + "miku-caelestia-dashboard", "weather"]', sidebar)
        self.assertIn('"applications.open": [bin + "miku-end4-overview"]', sidebar)
        self.assertIn('"notifications.open": [bin + "miku-end4-notifications", "toggle"]', sidebar)
        self.assertIn('"assistant.open": [bin + "miku-end4-surface", "assistant"]', sidebar)
        self.assertIn('"cheatsheet.open": [bin + "miku-end4-surface", "cheatsheet"]', sidebar)
        self.assertIn('"settings.open": [bin + "miku-caelestia-settings"]', sidebar)
        self.assertIn('"shortcuts.open": [bin + "miku-end4-surface", "cheatsheet"]', sidebar)

    def test_caelestia_host_omits_the_upstream_service_loader(self):
        shell = (ROOT / ".config/quickshell/miku-caelestia/shell.qml").read_text()
        window = (ROOT / ".config/quickshell/miku-caelestia/MikuDashboardWindow.qml").read_text()
        audio_shell = (ROOT / ".config/quickshell/miku-caelestia/audio-shell.qml").read_text()
        audio_window = (ROOT / ".config/quickshell/miku-caelestia/MikuAudioWindow.qml").read_text()

        self.assertIn("MikuDashboardWindow {}", shell)
        self.assertNotIn("ServiceLoader", shell)
        self.assertIn("MikuAudioWindow {}", audio_shell)
        self.assertNotIn("ServiceLoader", audio_shell)
        self.assertNotIn("NotificationServer", shell + window + audio_shell + audio_window)
        self.assertIn("Qt.callLater(Qt.quit)", window)
        self.assertIn("Qt.callLater(Qt.quit)", audio_window)
        self.assertIn('function status(): string { return "ready"; }', window)

    def test_caelestia_weather_uses_miku_location_without_legacy_popup(self):
        launcher = (ROOT / ".local/bin/miku-caelestia-dashboard").read_text()
        window = (ROOT / ".config/quickshell/miku-caelestia/MikuDashboardWindow.qml").read_text()

        self.assertIn('config_path = config_home / "miku/weather.json"', launcher)
        self.assertIn('environment["MIKU_WEATHER_LOCATION"]', launcher)
        self.assertIn('environment["MIKU_WEATHER_DISABLE_IP"] = "1"', launcher)
        self.assertIn('required=action == "weather"', launcher)
        self.assertIn('GlobalConfig.services.weatherLocation = weatherLocation', window)
        self.assertFalse((ROOT / ".local/bin/miku-weather-popup").exists())
        self.assertFalse((ROOT / ".config/quickshell/miku/weather").exists())

    def test_audio_uses_transient_caelestia_pipewire_surface(self):
        launcher = (ROOT / ".local/bin/miku-caelestia-audio").read_text()
        window = (ROOT / ".config/quickshell/miku-caelestia/MikuAudioWindow.qml").read_text()
        sidebar = (ROOT / ".config/quickshell/miku/sidebar/shell.qml").read_text()

        self.assertIn('return Path.home() / ".cache/miku/caelestia-audio"', launcher)
        self.assertIn("fcntl.LOCK_EX", launcher)
        self.assertIn("BarPopouts.AudioPopout", window)
        self.assertNotIn("Nexus {", window)
        self.assertIn('"audio.open": [bin + "miku-caelestia-audio"]', sidebar)

    def test_session_ui_routes_actions_through_miku_owner(self):
        launcher = (ROOT / ".local/bin/miku-caelestia-session").read_text()
        owner = (ROOT / ".local/bin/miku-session-action").read_text()
        window = (ROOT / ".config/quickshell/miku-caelestia/MikuSessionWindow.qml").read_text()
        sidebar = (ROOT / ".config/quickshell/miku/sidebar/shell.qml").read_text()

        self.assertIn("Session.Content", window)
        self.assertIn('"XDG_CONFIG_HOME"', launcher)
        self.assertIn("fcntl.LOCK_EX", launcher)
        for action in ("logout", "poweroff", "hibernate", "reboot"):
            self.assertIn(f'[owner, "{action}"]', launcher)
        self.assertIn("miku-confirm", owner)
        self.assertIn('"session.open": [bin + "miku-caelestia-session"]', sidebar)

    def test_nexus_replaces_legacy_settings_without_loading_caelestia_services(self):
        launcher = (ROOT / '.local/bin/miku-caelestia-settings').read_text()
        shell = (ROOT / '.config/quickshell/miku-caelestia/settings-shell.qml').read_text()
        page = (ROOT / '.config/quickshell/miku-caelestia/MikuAppearancePage.qml').read_text()
        legacy = (ROOT / '.local/bin/miku-shell').read_text()
        self.assertIn('modules/nexus/PageCompRegistry.qml', launcher)
        self.assertIn('MikuAppearancePage {}', launcher)
        self.assertIn('WallpaperSelect {}', launcher)
        self.assertIn('WallpaperCategory {}', launcher)
        self.assertIn('miku-wallpaper-select', launcher)
        self.assertIn('CAELESTIA_WALLPAPERS_DIR', launcher)
        self.assertIn('MikuSettingsWindow {}', shell)
        self.assertNotIn('ServiceLoader', shell)
        for owner in ('miku-appearance', 'miku-profile-menu', 'miku-wallpaper-menu', 'miku-preferences'):
            self.assertIn(owner, page)
        self.assertIn("if page == 'studio':", legacy)
        self.assertIn('miku-caelestia-settings', legacy)

    def test_caelestia_wallpaper_picker_uses_miku_transaction_owner(self):
        owner = (ROOT / '.local/bin/miku-wallpaper-select').read_text()
        page = (ROOT / '.config/quickshell/miku-caelestia/MikuAppearancePage.qml').read_text()
        self.assertIn('[PROFILE, "preview", wallpaper]', owner)
        self.assertIn('[PROFILE, "preview-apply"]', owner)
        self.assertIn('[PROFILE, "preview-revert"]', owner)
        self.assertIn('root.nState.openSubPage(1)', page)
        self.assertIn('miku-wallpaper-menu', page)

    def test_end4_host_is_pinned_isolated_and_transient(self):
        launcher = (ROOT / ".local/bin/miku-end4-surface").read_text()
        shell = (ROOT / ".config/quickshell/miku-end4/shell.qml").read_text()
        global_states = (ROOT / ".config/quickshell/miku-end4/GlobalStates.qml").read_text()
        installer = (ROOT / ".local/bin/miku-install-upstream-ui").read_text()

        self.assertIn(f'PINNED_REVISION = "{END4_REVISION}"', launcher)
        self.assertIn(f'revision="{END4_REVISION}"', installer)
        self.assertIn(f'shapes_revision="{SHAPES_REVISION}"', installer)
        for variable in ("XDG_CONFIG_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME"):
            self.assertIn(variable, launcher)
        self.assertIn("Overview {}", shell)
        self.assertIn("Qt.callLater(Qt.quit)", shell)
        self.assertIn("integrate_overview_app_launch(runtime)", launcher)
        self.assertIn('Quickshell.execDetached(["gtk-launch"', launcher)
        self.assertIn('"applications-other-symbolic"', launcher)
        selection = launcher.split('item_new = """', 1)[1].split('"""', 1)[0]
        self.assertIn("root.itemExecute()", selection)
        self.assertNotIn("GlobalStates.overviewOpen = false", selection)
        self.assertNotIn("NotificationServer", shell + global_states)
        self.assertIn('"ai": {"tool": "none"}', launcher)
        self.assertIn('"translator": {"enable": True', launcher)
        self.assertIn('"allowNsfw": False', launcher)
        self.assertIn("fcntl.LOCK_EX", launcher)
        self.assertIn("function status(): string", shell)

    def test_nexus_uses_miku_system_palette_and_an_opaque_surface(self):
        window = (ROOT / '.config/quickshell/miku-caelestia/MikuSettingsWindow.qml').read_text()
        self.assertIn('color: Colours.palette.m3surfaceContainerLow', window)
        self.assertIn('blobColour: Colours.palette.m3surfaceContainerLow', window)
        self.assertIn('color: Colours.palette.m3scrim', window)

    def test_file_manager_uses_installed_native_or_flatpak_owner(self):
        launcher = (ROOT / ".local/bin/miku-file-manager").read_text()
        self.assertIn("for manager in dolphin nautilus nemo thunar", launcher)
        self.assertIn("flatpak run org.kde.dolphin", launcher)
        self.assertIn("kitty --class MikuFiles -e yazi", launcher)

    def test_upstream_colours_are_derived_from_miku_appearance(self):
        with tempfile.TemporaryDirectory(prefix="miku-upstream-theme-") as directory:
            home = Path(directory)
            appearance = home / ".config/miku/appearance/current.json"
            appearance.parent.mkdir(parents=True)
            tokens = json.loads((ROOT / ".config/miku/appearance/dark.json").read_text())
            appearance.write_text(json.dumps(tokens))
            end4_state = home / "isolated-end4-state"
            environment = os.environ.copy()
            environment.update({"HOME": str(home), "MIKU_END4_STATE_HOME": str(end4_state)})

            subprocess.run([str(ROOT / ".local/bin/miku-upstream-theme")], env=environment, check=True)

            caelestia = json.loads((home / ".local/state/caelestia/scheme.json").read_text())
            end4 = json.loads((end4_state / "user/generated/colors.json").read_text())
            self.assertEqual(caelestia["mode"], "dark")
            self.assertEqual(caelestia["colours"]["primary"], tokens["accent"].removeprefix("#"))
            self.assertEqual(end4["primary"], tokens["accent"])
            self.assertEqual(end4["surface_container"], tokens["surface_alt"])
            self.assertFalse(any(name.startswith('term') for name in end4))

    def test_miku_palette_maps_to_standard_dark_upstream_mode(self):
        with tempfile.TemporaryDirectory(prefix="miku-upstream-theme-") as directory:
            home = Path(directory)
            appearance = home / ".config/miku/appearance/current.json"
            appearance.parent.mkdir(parents=True)
            tokens = json.loads((ROOT / ".config/miku/appearance/miku.json").read_text())
            appearance.write_text(json.dumps(tokens))
            environment = {**os.environ, "HOME": str(home),
                           "MIKU_END4_STATE_HOME": str(home / "end4-state")}
            subprocess.run([str(ROOT / ".local/bin/miku-upstream-theme")], env=environment, check=True)
            caelestia = json.loads((home / ".local/state/caelestia/scheme.json").read_text())
            self.assertEqual(caelestia["mode"], "dark")
            self.assertEqual(caelestia["colours"]["surfaceContainerLow"], tokens["surface"].removeprefix("#"))

    def test_upstream_licenses_and_credit_are_explicit(self):
        credits = (ROOT / "docs/miku/UPSTREAM_UI_CREDITS.md").read_text()
        for name in (
            "caelestia-shell-GPL-3.0.txt",
            "end-4-dots-GPL-3.0.txt",
            "rounded-polygon-qmljs-Apache-2.0.txt",
        ):
            self.assertTrue((ROOT / "third_party/licenses" / name).is_file())
            self.assertIn(name, credits)
        self.assertIn(END4_REVISION, credits)
        self.assertIn(SHAPES_REVISION, credits)


if __name__ == "__main__":
    unittest.main(verbosity=2)
