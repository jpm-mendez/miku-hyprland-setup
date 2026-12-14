import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    readonly property string statePath: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/miku/current-video-wallpaper"
    property string videoSource: Quickshell.env("MIKU_VIDEO_PATH") || "file:///home/paupau/Downloads/miku wallpaper/light.mp4"
    readonly property bool isDark: videoSource.indexOf("dark.mp4") !== -1

    FileView {
        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const next = text().trim();
            if (next && next !== root.videoSource) {
                root.videoSource = next;
            }
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "miku-video-wallpaper"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Video {
                id: lightVid
                anchors.fill: parent
                source: "file:///home/paupau/Downloads/miku wallpaper/light.mp4"
                fillMode: VideoOutput.PreserveAspectCrop
                loops: MediaPlayer.Infinite
                muted: true
                visible: !root.isDark
                Component.onCompleted: if (!root.isDark) play()
                Connections {
                    target: root
                    function onIsDarkChanged() {
                        if (!root.isDark) lightVid.play();
                        else lightVid.pause();
                    }
                }
            }

            Video {
                id: darkVid
                anchors.fill: parent
                source: "file:///home/paupau/Downloads/miku wallpaper/dark.mp4"
                fillMode: VideoOutput.PreserveAspectCrop
                loops: MediaPlayer.Infinite
                muted: true
                visible: root.isDark
                Component.onCompleted: if (root.isDark) play()
                Connections {
                    target: root
                    function onIsDarkChanged() {
                        if (root.isDark) darkVid.play();
                        else darkVid.pause();
                    }
                }
            }
        }
    }
}
