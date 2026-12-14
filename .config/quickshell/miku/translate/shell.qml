import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Translate card: type, press Enter, read the result underneath. Esc closes.
ShellRoot {
    id: root
    readonly property string home: Quickshell.env("HOME")
    property string lang: Quickshell.env("MIKU_LANG") || "en"
    property string result: ""
    property bool busy: false
    property var pal: ({surface: "#E6FFFD", surface_alt: "#DDF9F6", surface_elevated: "#FFFFFF",
        text: "#071A18", text_secondary: "#1F3D3A", accent: "#00BDAD", outline: "#97E8E0"})
    readonly property var languages: [
        {code: "en", name: "English"}, {code: "ja", name: "Japanese"}, {code: "tl", name: "Filipino"}]

    function translate() {
        const words = input.text.trim();
        if (!words.length || root.busy) return;
        root.busy = true;
        root.result = "";
        worker.command = ["sh", "-c",
            'command -v trans >/dev/null || { echo "Install translate-shell first."; exit 1; }; trans -b ":$1" -- "$2"',
            "sh", root.lang, words];
        worker.running = true;
    }

    FileView {
        path: root.home + "/.config/miku/appearance/current.json"
        onLoaded: {
            try { root.pal = JSON.parse(text()); }
            catch (error) { console.warn("palette:", error); }
        }
    }
    Process {
        id: worker
        stdout: StdioCollector { id: output }
        onExited: code => {
            root.busy = false;
            const answer = output.text.trim();
            root.result = answer.length ? answer : "Could not translate. Check your internet.";
            if (code === 0 && answer.length) Quickshell.execDetached(["wl-copy", "--", answer]);
        }
    }

    PanelWindow {
        implicitWidth: 560
        implicitHeight: body.implicitHeight + 32
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "miku-translate"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.fill: parent
            radius: 18
            color: root.pal.surface
            border.width: 1
            border.color: root.pal.outline

            Column {
                id: body
                x: 16; y: 16; width: parent.width - 32; spacing: 12

                Row {
                    spacing: 8
                    Repeater {
                        model: root.languages
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool chosen: root.lang === modelData.code
                            width: name.implicitWidth + 24; height: 30; radius: 15
                            color: chosen ? root.pal.accent : root.pal.surface_alt
                            border.width: 1; border.color: root.pal.outline
                            Text { id: name; anchors.centerIn: parent; text: "To " + modelData.name; color: root.pal.text; font.pixelSize: 12 }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: { root.lang = modelData.code; input.forceActiveFocus(); root.translate(); }
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width; height: 46; radius: 12
                    color: root.pal.surface_elevated
                    border.width: 1; border.color: root.pal.accent
                    TextInput {
                        id: input
                        anchors.fill: parent; anchors.margins: 13
                        color: root.pal.text; font.pixelSize: 15; clip: true
                        focus: true
                        Component.onCompleted: forceActiveFocus()
                        onAccepted: root.translate()
                        Keys.onEscapePressed: Qt.quit()
                        Text {
                            visible: input.text.length === 0
                            text: "Type here, then press Enter"
                            color: root.pal.text_secondary; font.pixelSize: 15
                        }
                    }
                }

                Text {
                    visible: text.length > 0
                    width: parent.width; wrapMode: Text.Wrap
                    text: root.busy ? "Translating..." : root.result
                    textFormat: Text.PlainText
                    color: root.pal.text; font.pixelSize: 18
                }
                Text {
                    text: root.result.length ? "Copied. Ctrl+V pastes it.   Esc closes." : "Enter translates.   Esc closes."
                    color: root.pal.text_secondary; font.pixelSize: 11
                }
            }
        }
    }
}
