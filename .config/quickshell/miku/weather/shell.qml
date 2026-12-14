import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Weather card. Colors follow the light / miku / dark choice in the side panel.
ShellRoot {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string helper: home + "/.local/bin/miku-weather"
    readonly property string posPath: home + "/.config/miku/weather-widget.json"
    property var pal: ({surface: "#E6FFFD", surface_alt: "#DDF9F6", surface_elevated: "#FFFFFF",
        text: "#1E3735", text_secondary: "#4F706C", accent: "#00BDAD", outline: "#97E8E0"})
    property var wx: ({status: "loading"})
    property string note: ""
    readonly property bool ready: (wx.status === "ok" || wx.status === "stale") && !!wx.current
    property bool editing: false
    property int posLeft: 380
    property int posTop: 50

    function load(action) { query.command = [helper, action]; query.running = true; }
    function savePos() {
        savePosProc.command = ["python3", "-c",
            "import json,sys; p=sys.argv[1]; d={\"left\":int(sys.argv[2]),\"top\":int(sys.argv[3])}; open(p,\"w\").write(json.dumps(d))",
            root.posPath, String(Math.round(panel.margins.left)), String(Math.round(panel.margins.top))];
        savePosProc.running = true;
    }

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
        path: root.posPath
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text());
                if (typeof d.left === "number") root.posLeft = d.left;
                if (typeof d.top === "number") root.posTop = d.top;
            } catch (e) {}
        }
    }
    Process { id: savePosProc }
    Process {
        id: query
        command: [root.helper, "status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.wx = JSON.parse(text); }
                catch (error) { root.wx = ({status: "error", message: "Could not read the weather"}); }
                root.editing = root.wx.status === "setup";
            }
        }
    }
    Process {
        id: saveCity
        stdout: StdioCollector {
            onStreamFinished: {
                let result = {};
                try { result = JSON.parse(text); } catch (error) {}
                if (result.saved) { root.note = ""; root.editing = false; root.load("refresh"); }
                else root.note = result.message || "Could not save that city";
            }
        }
    }

    PanelWindow {
        id: panel
        anchors { left: true; top: true }
        margins { left: root.posLeft; top: root.posTop }
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 380
        implicitHeight: card.implicitHeight
        color: "transparent"
        WlrLayershell.namespace: "miku-weather"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: root.editing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            id: card
            width: parent.width
            implicitHeight: body.implicitHeight + 32
            height: implicitHeight
            radius: 22
            color: root.pal.surface
            border.width: 1
            border.color: root.pal.outline
            focus: true
            Keys.onEscapePressed: if (root.editing) root.editing = false; else Qt.quit()

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property real startX: 0
                property real startY: 0
                onPressed: mouse => { startX = mouse.x; startY = mouse.y; }
                onPositionChanged: mouse => {
                    if (!pressed) return;
                    const maxW = panel.screen ? panel.screen.width - panel.width : 1540;
                    const maxH = panel.screen ? panel.screen.height - panel.height : 800;
                    panel.margins.left = Math.max(0, Math.min(maxW, panel.margins.left + (mouse.x - startX)));
                    panel.margins.top = Math.max(32, Math.min(maxH, panel.margins.top + (mouse.y - startY)));
                }
                onReleased: {
                    root.posLeft = Math.round(panel.margins.left);
                    root.posTop = Math.round(panel.margins.top);
                    root.savePos();
                }
            }

            Column {
                id: body
                x: 16; y: 16; width: parent.width - 32; spacing: 12

                RowLayout {
                    width: parent.width
                    Text {
                        Layout.fillWidth: true
                        text: root.ready ? root.wx.location.name : "Weather"
                        color: root.pal.text; font.pixelSize: 18; font.bold: true; elide: Text.ElideRight
                    }
                    Chip { pal: root.pal; label: "City"; onPressed: { root.editing = !root.editing; root.note = ""; } }
                    Chip { pal: root.pal; label: "Refresh"; onPressed: root.load("refresh") }
                    Chip { pal: root.pal; label: "Close"; onPressed: Qt.quit() }
                }

                Rectangle {
                    visible: root.editing
                    width: parent.width; height: 40; radius: 12
                    color: root.pal.surface_elevated
                    border.width: 1; border.color: root.pal.accent
                    TextInput {
                        id: city
                        anchors.fill: parent; anchors.margins: 10
                        color: root.pal.text; font.pixelSize: 14; clip: true
                        onVisibleChanged: if (visible) forceActiveFocus()
                        onAccepted: if (text.trim().length) {
                            root.note = "Searching...";
                            saveCity.command = [root.helper, "set", text.trim()];
                            saveCity.running = true;
                        }
                        Keys.onEscapePressed: root.editing = false
                        Text {
                            visible: city.text.length === 0
                            text: "Type your city and press Enter"
                            color: root.pal.text_secondary; font.pixelSize: 14
                        }
                    }
                }
                Text {
                    visible: root.note.length > 0
                    width: parent.width; wrapMode: Text.Wrap
                    text: root.note; color: root.pal.text_secondary; font.pixelSize: 12
                }
                Text {
                    visible: !root.ready && !root.editing
                    width: parent.width; wrapMode: Text.Wrap
                    text: root.wx.status === "loading" ? "Loading..." : (root.wx.message || "Weather is unavailable")
                    color: root.pal.text_secondary; font.pixelSize: 13
                }

                RowLayout {
                    visible: root.ready
                    width: parent.width; spacing: 16
                    Text {
                        text: root.ready ? root.wx.current.temperature + "°" : ""
                        color: root.pal.accent; font.pixelSize: 56; font.bold: true
                    }
                    Column {
                        Layout.fillWidth: true; spacing: 2
                        Text { text: root.ready ? root.wx.current.condition : ""; color: root.pal.text; font.pixelSize: 16; font.bold: true }
                        Text { text: root.ready ? "Feels like " + root.wx.current.feels_like + "°" : ""; color: root.pal.text_secondary; font.pixelSize: 12 }
                        Text { text: root.ready ? "High " + root.wx.current.high + "°   Low " + root.wx.current.low + "°" : ""; color: root.pal.text_secondary; font.pixelSize: 12 }
                    }
                }
                Text {
                    visible: root.ready
                    text: root.ready ? "Humidity " + root.wx.current.humidity + "%   Rain " + root.wx.current.precipitation_chance
                        + "%   Wind " + root.wx.current.wind_speed + " " + root.wx.units.wind : ""
                    color: root.pal.text_secondary; font.pixelSize: 12
                }
                Row {
                    visible: root.ready
                    width: parent.width; spacing: 6
                    Repeater {
                        model: root.ready ? root.wx.hourly.slice(0, 5) : []
                        delegate: Rectangle {
                            required property var modelData
                            width: (body.width - 24) / 5; height: 70; radius: 12
                            color: root.pal.surface_alt
                            Column {
                                anchors.centerIn: parent; spacing: 3
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.time.slice(11, 16); color: root.pal.text_secondary; font.pixelSize: 10 }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.temperature + "°"; color: root.pal.text; font.pixelSize: 16; font.bold: true }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "rain " + modelData.precipitation_chance + "%"; color: root.pal.accent; font.pixelSize: 9 }
                            }
                        }
                    }
                }
                Text {
                    visible: root.wx.status === "stale"
                    text: "Offline: showing the last saved weather"
                    color: root.pal.text_secondary; font.pixelSize: 11
                }
            }
        }
    }

    component Chip: Rectangle {
        id: chip
        property var pal: ({})
        property string label: ""
        signal pressed()
        implicitWidth: chipText.implicitWidth + 18; implicitHeight: 28; radius: 14
        color: hover.hovered ? chip.pal.surface_elevated : chip.pal.surface_alt
        border.width: 1; border.color: chip.pal.outline
        Text { id: chipText; anchors.centerIn: parent; text: chip.label; color: chip.pal.text; font.pixelSize: 11 }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: chip.pressed() }
    }
}
