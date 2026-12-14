import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

// Small music player that sits on the desktop, under your windows. Drag it to move it.
ShellRoot {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string saved: home + "/.config/miku/music-widget.json"
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) || players.find(p => p.trackTitle) || null
    property var pal: ({surface: "#E6FFFD", surface_alt: "#DDF9F6", text: "#071A18",
        text_secondary: "#1F3D3A", accent: "#00BDAD", outline: "#97E8E0"})

    FileView {
        path: root.home + "/.config/miku/appearance/current.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.pal = JSON.parse(text()); }
            catch (error) { console.warn("palette:", error); }
        }
    }
    FileView {
        path: root.saved
        printErrors: false
        onLoaded: {
            try {
                const spot = JSON.parse(text());
                widget.posX = spot.x; widget.posY = spot.y;
            } catch (error) {}
        }
    }
    Timer {
        interval: 1000; repeat: true
        running: !!root.player && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    PanelWindow {
        id: widget
        // -1 means "not moved yet": start in the bottom right corner.
        property real posX: -1
        property real posY: -1
        readonly property real maxX: screen ? screen.width - implicitWidth : 0
        readonly property real maxY: screen ? screen.height - implicitHeight : 0
        anchors { left: true; top: true }
        margins.left: posX < 0 ? Math.max(0, maxX - 24) : Math.max(0, Math.min(maxX, posX))
        margins.top: posY < 0 ? Math.max(0, maxY - 24) : Math.max(0, Math.min(maxY, posY))
        implicitWidth: 320
        implicitHeight: 112
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "miku-music-widget"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            radius: 20
            color: root.pal.surface
            border.width: 1
            border.color: root.pal.outline

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeAllCursor
                property real startX
                property real startY
                onPressed: mouse => {
                    startX = mouse.x; startY = mouse.y;
                    widget.posX = widget.margins.left; widget.posY = widget.margins.top;
                }
                onPositionChanged: mouse => {
                    widget.posX = Math.max(0, Math.min(widget.maxX, widget.posX + mouse.x - startX));
                    widget.posY = Math.max(0, Math.min(widget.maxY, widget.posY + mouse.y - startY));
                }
                onReleased: Quickshell.execDetached(["sh", "-c", 'printf %s "$1" > "$2"', "sh",
                    JSON.stringify({x: Math.round(widget.posX), y: Math.round(widget.posY)}), root.saved])
            }

            Image {
                id: fallback
                x: 12; y: 12; width: 88; height: 88
                source: "file://" + root.home + "/.config/quickshell/miku/sidebar/assets/art/music-art.png"
                fillMode: Image.PreserveAspectCrop
                mipmap: true
                visible: cover.status !== Image.Ready
                onStatusChanged: if (status === Image.Error)
                    source = "file://" + root.home + "/.config/quickshell/miku/sidebar/assets/art/miku-avatar-hd.png"
            }
            Image {
                id: cover
                anchors.fill: fallback
                source: root.player ? root.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                mipmap: true
                visible: status === Image.Ready
            }

            Column {
                x: 112; y: 12; width: parent.width - 124; spacing: 5
                Text {
                    width: parent.width; elide: Text.ElideRight
                    text: root.player ? (root.player.trackTitle || "Unknown song") : "No music playing"
                    color: root.pal.text; font.pixelSize: 14; font.bold: true
                }
                Text {
                    width: parent.width; elide: Text.ElideRight
                    text: root.player ? (root.player.trackArtist || root.player.identity) : "Press play to open the player"
                    color: root.pal.text_secondary; font.pixelSize: 11
                }
                Rectangle {
                    width: parent.width; height: 4; radius: 2
                    color: root.pal.surface_alt
                    Rectangle {
                        height: parent.height; radius: 2
                        color: root.pal.accent
                        width: root.player && root.player.length > 0
                            ? parent.width * Math.min(1, root.player.position / root.player.length) : 0
                    }
                }
                Row {
                    spacing: 8
                    Control {
                        label: "⏮"
                        onPressed: if (root.player && root.player.canGoPrevious) root.player.previous()
                    }
                    Control {
                        label: root.player && root.player.isPlaying ? "⏸" : "▶"
                        onPressed: {
                            if (root.player && root.player.canTogglePlaying) root.player.togglePlaying();
                            else Quickshell.execDetached(["amberol"]);
                        }
                    }
                    Control {
                        label: "⏭"
                        onPressed: if (root.player && root.player.canGoNext) root.player.next()
                    }
                }
            }
        }
    }

    component Control: Rectangle {
        id: control
        property string label: ""
        signal pressed()
        width: 44; height: 30; radius: 15
        color: area.containsMouse ? root.pal.accent : root.pal.surface_alt
        border.width: 1; border.color: root.pal.outline
        Text { anchors.centerIn: parent; text: control.label; color: root.pal.text; font.pixelSize: 14 }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: control.pressed()
        }
    }
}
