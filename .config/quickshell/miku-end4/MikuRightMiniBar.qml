import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "modules/common"
import "modules/common/widgets"

PanelWindow {
    id: miniPanel
    property var pal: ({
        surface: "#88D9D0",
        surface_elevated: "#B5F0E9",
        text: "#051917",
        accent: "#E682A8",
        outline: "#3E9990"
    })
    readonly property color bgColor: pal.surface || "#88D9D0"
    readonly property color hoverColor: pal.surface_elevated || "#B5F0E9"
    readonly property color fgColor: pal.text || "#051917"
    readonly property color accentColor: pal.accent || "#E682A8"
    readonly property color borderColor: pal.outline || "#3E9990"

    FileView {
        path: Quickshell.env("HOME") + "/.config/miku/appearance/current.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { miniPanel.pal = JSON.parse(text()); } catch (e) {}
        }
    }

    anchors { right: true }
    margins { right: 8 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 52
    implicitHeight: col.implicitHeight + 18
    color: "transparent"
    WlrLayershell.namespace: "miku-right-minibar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: 26
        color: Qt.rgba(miniPanel.bgColor.r, miniPanel.bgColor.g, miniPanel.bgColor.b, 0.94)
        border.width: 1
        border.color: miniPanel.borderColor

        ColumnLayout {
            id: col
            anchors.centerIn: parent
            spacing: 6

            MiniBtn {
                iconName: "edit"
                tip: "Open right bar"
                onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-end4-notifications", "open"])
            }
            MiniBtn {
                iconName: "restart_alt"
                tip: "Reload Hyprland & Quickshell"
                onTriggered: {
                    Quickshell.execDetached(["hyprctl", "reload"]);
                    Quickshell.reload(true);
                }
            }
            Item {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 48
                Layout.preferredHeight: 44
                clip: true
                AnimatedImage {
                    width: 58
                    height: 58
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: -3
                    source: "file://" + Quickshell.env("HOME") + "/.config/miku/assets/kukuru.gif"
                    fillMode: Image.PreserveAspectFit
                    playing: true
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-end4-notifications", "open"])
                }
            }
            MiniBtn {
                iconName: "settings"
                tip: "Settings"
                onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-caelestia-settings"])
            }
            MiniBtn {
                iconName: "power_settings_new"
                tip: "Session"
                onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-caelestia-session"])
            }
        }
    }

    component MiniBtn: Rectangle {
        id: btn
        property string iconName: ""
        property string tip: ""
        signal triggered()
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 36
        Layout.preferredHeight: 36
        radius: 18
        color: ma.containsMouse ? miniPanel.hoverColor : "transparent"
        MaterialSymbol {
            anchors.centerIn: parent
            text: btn.iconName
            iconSize: 20
            color: ma.containsMouse ? miniPanel.accentColor : miniPanel.fgColor
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.triggered()
        }
    }
}
