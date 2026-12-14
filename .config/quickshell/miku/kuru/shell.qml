import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: panel
        anchors { right: true; bottom: true }
        margins { right: 24; bottom: 24 }
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 140
        implicitHeight: 140
        color: "transparent"
        WlrLayershell.namespace: "miku-kuru"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        AnimatedImage {
            anchors.fill: parent
            source: "file://" + Quickshell.env("HOME") + "/.config/miku/assets/kukuru.gif"
            fillMode: Image.PreserveAspectFit
            playing: true
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real startX: 0
            property real startY: 0
            onPressed: mouse => {
                if (mouse.button === Qt.RightButton) { Qt.quit(); return; }
                startX = mouse.x; startY = mouse.y;
            }
            onPositionChanged: mouse => {
                if (!(mouse.buttons & Qt.LeftButton)) return;
                const maxW = panel.screen ? panel.screen.width - panel.width : 1780;
                const maxH = panel.screen ? panel.screen.height - panel.height : 940;
                panel.margins.right = Math.max(0, Math.min(maxW, panel.margins.right - (mouse.x - startX)));
                panel.margins.bottom = Math.max(0, Math.min(maxH, panel.margins.bottom - (mouse.y - startY)));
            }
        }
    }
}
