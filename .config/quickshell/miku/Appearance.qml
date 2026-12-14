pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configRoot: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
    property string mode: "light"
    property var palette: ({
        mode: "light", background: "#DDF9F6", surface: "#E6FFFD",
        surface_alt: "#DDF9F6", surface_elevated: "#FFFFFF",
        surface_pressed: "#CCF4F0", text: "#1E3735",
        text_secondary: "#4F706C", text_muted: "#799E9A",
        accent: "#00BDAD", accent_hover: "#00CCBA",
        accent_pressed: "#0BAB9E", accent_soft: "#71FFF2",
        outline: "#97E8E0", outline_strong: "#67D9CD", focus: "#00BAA9",
        danger: "#D95E6A", warning: "#C88932", success: "#28A875",
        shadow: "rgba(26,64,60,0.16)", glow: "rgba(0,186,169,0.24)",
        scrim: "rgba(8,21,20,0.18)"
    })

    readonly property color background: palette.background
    readonly property color surface: palette.surface
    readonly property color surfaceAlt: palette.surface_alt
    readonly property color surfaceElevated: palette.surface_elevated
    readonly property color surfacePressed: palette.surface_pressed
    readonly property color text: palette.text
    readonly property color textSecondary: palette.text_secondary
    readonly property color textMuted: palette.text_muted
    readonly property color accent: palette.accent
    readonly property color accentHover: palette.accent_hover
    readonly property color accentPressed: palette.accent_pressed
    readonly property color accentSoft: palette.accent_soft
    readonly property color outline: palette.outline
    readonly property color outlineStrong: palette.outline_strong
    readonly property color focus: palette.focus
    readonly property color danger: palette.danger
    readonly property color warning: palette.warning
    readonly property color success: palette.success
    readonly property color shadow: palette.shadow
    readonly property color glow: palette.glow
    readonly property color scrim: palette.scrim

    function accept(value) {
        const required = ["mode", "background", "surface", "surface_alt",
            "surface_elevated", "surface_pressed", "text", "text_secondary",
            "text_muted", "accent", "accent_hover", "accent_pressed",
            "accent_soft", "outline", "outline_strong", "focus", "danger",
            "warning", "success", "shadow", "glow", "scrim"];
        if (!value || !["light", "miku", "dark"].includes(value.mode)
                || required.some(key => typeof value[key] !== "string"))
            throw new Error("invalid semantic appearance palette");
        root.palette = value;
        root.mode = value.mode;
    }

    property FileView source: FileView {
        path: root.configRoot + "/miku/appearance/current.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.accept(JSON.parse(text())); }
            catch (error) { console.warn("Miku appearance palette:", error); }
        }
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("Miku appearance palette unavailable:", error);
        }
    }
}
