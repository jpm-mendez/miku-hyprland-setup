import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    required property var controller
    property int tab: 0
    property int calOffset: 0
    property string customArtPath: ""
    property string customAvatarPath: ""
    property string uptimeText: "up ..."
    property string cpuModel: "CPU"
    property var wx: ({status: "loading"})
    readonly property var metrics: controller.state.metrics || ({})
    readonly property bool wxReady: (wx.status === "ok" || wx.status === "stale") && !!wx.current

    spacing: 10

    FileView {
        path: Quickshell.env("HOME") + "/.config/miku/music/art.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { root.customArtPath = JSON.parse(text()).path || ""; } catch (e) { root.customArtPath = ""; } }
        onLoadFailed: root.customArtPath = ""
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/miku/avatar/avatar.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const a = JSON.parse(text());
                const mode = Appearance.mode;
                root.customAvatarPath = (a.per_theme && a[mode]) ? a[mode] : (a.keep || a[mode] || "");
            } catch (e) { root.customAvatarPath = ""; }
        }
        onLoadFailed: root.customAvatarPath = ""
    }

    Process {
        id: wxProc
        command: [Quickshell.env("HOME") + "/.local/bin/miku-weather", "status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.wx = JSON.parse(text); } catch (e) {}
            }
        }
    }

    Process {
        id: sysProc
        command: ["bash", "-c", "uptime -p; awk -F: '/model name/{print $2; exit}' /proc/cpuinfo"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length > 0 && lines[0]) root.uptimeText = lines[0].trim();
                if (lines.length > 1 && lines[1]) root.cpuModel = lines[1].trim();
            }
        }
    }

    // Top 4-tab bar matching Denoax layout
    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 40
        Layout.minimumHeight: 40
        Layout.maximumHeight: 40
        spacing: 6

        Repeater {
            model: [
                {label: "Dashboard", icon: "grid_view"},
                {label: "Media", icon: "music_note"},
                {label: "Performance", icon: "speed"},
                {label: "Weather", icon: "cloud"}
            ]
            Rectangle {
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 10
                color: root.tab === index ? Qt.rgba(root.controller.accent.r, root.controller.accent.g, root.controller.accent.b, 0.18) : (tabMa.containsMouse ? Appearance.surfaceAlt : "transparent")
                border.width: root.tab === index ? 1 : 0
                border.color: root.controller.accent
                Column {
                    anchors.centerIn: parent
                    spacing: 1
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.icon
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 15
                        color: root.tab === index ? root.controller.accent : Appearance.textSecondary
                    }
                    KText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.label
                        font.pixelSize: 10
                        font.bold: root.tab === index
                        color: root.tab === index ? root.controller.accent : Appearance.textSecondary
                    }
                }
                MouseArea {
                    id: tabMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-menu-sound"]);
                        root.tab = index;
                    }
                }
            }
        }
    }

    // ================= TAB 0: DASHBOARD =================
    RowLayout {
        visible: root.tab === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        // Left + Center column
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            // Top row: Weather + Profile (strictly bounded height)
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 106
                Layout.minimumHeight: 106
                Layout.maximumHeight: 106
                spacing: 10

                // Weather mini card
                KCard {
                    Layout.preferredWidth: 180
                    Layout.minimumWidth: 180
                    Layout.maximumWidth: 180
                    Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10
                        Text {
                            text: "wb_sunny"
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 32
                            color: root.controller.accent
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            KText {
                                text: root.wxReady ? (root.wx.current.temperature + "°C") : "--°C"
                                font.pixelSize: 22
                                font.bold: true
                                color: root.controller.accent
                            }
                            KText {
                                text: root.wxReady ? root.wx.current.condition : "Weather"
                                font.pixelSize: 11
                                color: Appearance.textSecondary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tab = 3
                    }
                }

                // Customizable Profile card
                KCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12
                        CircleImage {
                            size: 72
                            borderColor: root.controller.accent
                            source: root.customAvatarPath ? ("file://" + encodeURI(root.customAvatarPath)) : Qt.resolvedUrl("sidebar/assets/art/miku-avatar-hd.png")
                            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-avatar", "menu"])
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            KText {
                                text: "PAULO · Hyprland"
                                font.pixelSize: 14
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            KText {
                                text: (root.controller.state.profile || "daily").replace(/^./, v => v.toUpperCase()) + " · " + Appearance.mode
                                font.pixelSize: 11
                                color: root.controller.accent
                            }
                            KText {
                                text: root.uptimeText
                                font.pixelSize: 10
                                color: Appearance.textSecondary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            // Bottom row: Vertical 12h Clock + Calendar + 3 Gauges
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                // Vertical 12-hour clock
                KCard {
                    Layout.preferredWidth: 82
                    Layout.minimumWidth: 82
                    Layout.maximumWidth: 82
                    Layout.fillHeight: true
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 2
                        KText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Qt.formatDateTime(root.controller.date, "hh")
                            font.pixelSize: 26
                            font.bold: true
                            color: root.controller.accent
                        }
                        KText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "···"
                            font.pixelSize: 12
                            color: Appearance.textSecondary
                        }
                        KText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Qt.formatDateTime(root.controller.date, "mm")
                            font.pixelSize: 26
                            font.bold: true
                            color: root.controller.accent
                        }
                        KText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Qt.formatDateTime(root.controller.date, "AP")
                            font.pixelSize: 11
                            font.bold: true
                            color: root.controller.accent
                        }
                    }
                }

                // Calendar card
                KCard {
                    id: calCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    readonly property date viewDate: new Date(root.controller.date.getFullYear(), root.controller.date.getMonth() + root.calOffset, 1)
                    readonly property int startDay: viewDate.getDay()
                    readonly property int daysInMonth: new Date(viewDate.getFullYear(), viewDate.getMonth() + 1, 0).getDate()
                    readonly property bool isCurrentMonth: root.calOffset === 0
                    readonly property int todayDay: root.controller.date.getDate()

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            KButton { text: "‹"; implicitWidth: 26; implicitHeight: 24; onClicked: root.calOffset -= 1 }
                            KText {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: Qt.formatDateTime(calCard.viewDate, "MMMM yyyy")
                                font.pixelSize: 12
                                font.bold: true
                                color: root.controller.accent
                            }
                            KButton { text: "›"; implicitWidth: 26; implicitHeight: 24; onClicked: root.calOffset += 1 }
                        }
                        GridLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            columns: 7
                            rowSpacing: 2
                            columnSpacing: 2
                            Repeater {
                                model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                                KText {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    font.pixelSize: 9
                                    font.bold: true
                                    color: root.controller.accent
                                }
                            }
                            Repeater {
                                model: 42
                                Rectangle {
                                    required property int index
                                    readonly property int dayNum: index - calCard.startDay + 1
                                    readonly property bool inMonth: dayNum >= 1 && dayNum <= calCard.daysInMonth
                                    readonly property bool isToday: calCard.isCurrentMonth && dayNum === calCard.todayDay
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 22
                                    radius: 11
                                    color: isToday ? root.controller.accent : "transparent"
                                    KText {
                                        anchors.centerIn: parent
                                        text: inMonth ? dayNum : ""
                                        font.pixelSize: 10
                                        font.bold: isToday
                                        color: isToday ? (Appearance.mode === "dark" ? Appearance.background : Appearance.surfaceElevated) : Appearance.text
                                    }
                                }
                            }
                        }
                    }
                }

                // 3 vertical circular gauges (CPU, RAM, Disk)
                KCard {
                    Layout.preferredWidth: 74
                    Layout.minimumWidth: 74
                    Layout.maximumWidth: 74
                    Layout.fillHeight: true
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 14
                        GaugeArc {
                            ratio: Math.min(1, (root.metrics.load || 0) / 4.0)
                            label: "CPU"
                            accent: root.controller.accent
                        }
                        GaugeArc {
                            ratio: root.metrics.memoryTotal ? Math.min(1, root.metrics.memory / root.metrics.memoryTotal) : 0
                            label: "RAM"
                            accent: root.controller.accent
                        }
                        GaugeArc {
                            ratio: root.metrics.diskTotal ? Math.min(1, (root.metrics.diskTotal - root.metrics.diskFree) / root.metrics.diskTotal) : 0
                            label: "DSK"
                            accent: root.controller.accent
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tab = 2
                    }
                }
            }
        }

        // Right column: Music card + spinning Kuru
        KCard {
            Layout.preferredWidth: 210
            Layout.minimumWidth: 210
            Layout.maximumWidth: 210
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8
                CircleImage {
                    Layout.alignment: Qt.AlignHCenter
                    size: 96
                    borderColor: root.controller.accent
                    source: root.controller.player && root.controller.player.trackArtUrl
                        ? root.controller.player.trackArtUrl
                        : (root.customArtPath ? ("file://" + encodeURI(root.customArtPath)) : Qt.resolvedUrl("sidebar/assets/art/music-art.png"))
                    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-music-art", "menu"])
                }
                KText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.controller.player ? (root.controller.player.trackTitle || "Untitled track") : "Nothing playing"
                    font.pixelSize: 13
                    font.bold: true
                    color: root.controller.accent
                    elide: Text.ElideRight
                }
                KText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.controller.player ? (root.controller.player.trackArtist || "Unknown artist") : "Open music popup"
                    font.pixelSize: 10
                    color: Appearance.textSecondary
                    elide: Text.ElideRight
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 6
                    KButton {
                        text: "⏮"; implicitWidth: 36; implicitHeight: 32
                        enabled: !!root.controller.player && root.controller.player.canGoPrevious
                        onClicked: root.controller.player.previous()
                    }
                    KButton {
                        text: root.controller.player && root.controller.player.isPlaying ? "⏸" : "▶"
                        accent: root.controller.accent; selected: true
                        implicitWidth: 44; implicitHeight: 32
                        enabled: !!root.controller.player && root.controller.player.canTogglePlaying
                        onClicked: root.controller.player.togglePlaying()
                    }
                    KButton {
                        text: "⏭"; implicitWidth: 36; implicitHeight: 32
                        enabled: !!root.controller.player && root.controller.player.canGoNext
                        onClicked: root.controller.player.next()
                    }
                }
                Item { Layout.fillHeight: true }
                AnimatedImage {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 74
                    Layout.preferredHeight: 74
                    source: "file://" + Quickshell.env("HOME") + "/.config/miku/assets/kukuru.gif"
                    fillMode: Image.PreserveAspectFit
                    playing: true
                }
            }
        }
    }

    // ================= TAB 1: MEDIA =================
    KCard {
        visible: root.tab === 1
        Layout.fillWidth: true
        Layout.fillHeight: true
        RowLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 24
            CircleImage {
                size: 185
                borderColor: root.controller.accent
                source: root.controller.player && root.controller.player.trackArtUrl
                    ? root.controller.player.trackArtUrl
                    : (root.customArtPath ? ("file://" + encodeURI(root.customArtPath)) : Qt.resolvedUrl("sidebar/assets/art/music-art.png"))
                onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-music-art", "menu"])
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10
                KText {
                    text: root.controller.player ? root.controller.player.identity : "Music Player"
                    color: root.controller.accent
                    font.pixelSize: 12
                    font.bold: true
                }
                KText {
                    text: root.controller.player ? (root.controller.player.trackTitle || "Untitled track") : "Nothing playing"
                    font.pixelSize: 22
                    font.bold: true
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    Layout.fillWidth: true
                }
                KText {
                    text: root.controller.player ? (root.controller.player.trackArtist || "Unknown artist") : "Play audio from any MPRIS app"
                    color: Appearance.textSecondary
                    font.pixelSize: 13
                    Layout.fillWidth: true
                }
                Item { Layout.fillHeight: true }
                RowLayout {
                    spacing: 10
                    KButton {
                        text: "⏮  Prev"; implicitWidth: 96
                        enabled: !!root.controller.player && root.controller.player.canGoPrevious
                        onClicked: root.controller.player.previous()
                    }
                    KButton {
                        text: root.controller.player && root.controller.player.isPlaying ? "Pause" : "Play"
                        accent: root.controller.accent; selected: true; implicitWidth: 110
                        enabled: !!root.controller.player && root.controller.player.canTogglePlaying
                        onClicked: root.controller.player.togglePlaying()
                    }
                    KButton {
                        text: "Next  ⏭"; implicitWidth: 96
                        enabled: !!root.controller.player && root.controller.player.canGoNext
                        onClicked: root.controller.player.next()
                    }
                    KButton {
                        text: "Music Popup"
                        onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-music-popup", "toggle"])
                    }
                }
            }
        }
    }

    // ================= TAB 2: PERFORMANCE =================
    GridLayout {
        visible: root.tab === 2
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 3
        rowSpacing: 10
        columnSpacing: 10

        KCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8
                KText { text: "CPU"; color: root.controller.accent; font.pixelSize: 12; font.bold: true }
                KText { text: root.cpuModel; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Item { Layout.fillHeight: true }
                KText { text: "Load (1m): " + (root.metrics.load !== undefined ? root.metrics.load : "—"); font.pixelSize: 16; font.bold: true; color: root.controller.accent }
            }
        }

        KCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8
                KText { text: "Memory"; color: root.controller.accent; font.pixelSize: 12; font.bold: true }
                Item { Layout.fillHeight: true }
                RowLayout {
                    spacing: 12
                    GaugeArc {
                        size: 56
                        ratio: root.metrics.memoryTotal ? Math.min(1, root.metrics.memory / root.metrics.memoryTotal) : 0
                        label: root.metrics.memoryTotal ? Math.round((root.metrics.memory / root.metrics.memoryTotal) * 100) + "%" : "—"
                        accent: root.controller.accent
                    }
                    KText {
                        text: root.metrics.memory !== undefined ? (root.metrics.memory + " / " + root.metrics.memoryTotal + " GB") : "—"
                        font.pixelSize: 13
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }

        KCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8
                KText { text: "Storage"; color: root.controller.accent; font.pixelSize: 12; font.bold: true }
                Item { Layout.fillHeight: true }
                RowLayout {
                    spacing: 12
                    GaugeArc {
                        size: 56
                        ratio: root.metrics.diskTotal ? Math.min(1, (root.metrics.diskTotal - root.metrics.diskFree) / root.metrics.diskTotal) : 0
                        label: root.metrics.diskTotal ? Math.round(((root.metrics.diskTotal - root.metrics.diskFree) / root.metrics.diskTotal) * 100) + "%" : "—"
                        accent: root.controller.accent
                    }
                    KText {
                        text: root.metrics.diskFree !== undefined ? (root.metrics.diskFree + " / " + root.metrics.diskTotal + " GB free") : "—"
                        font.pixelSize: 13
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }

        KCard {
            Layout.columnSpan: 3
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 20
                KText { text: "Network: " + (root.controller.state.network || "Offline"); font.pixelSize: 13; Layout.fillWidth: true }
                KText { text: "Uptime: " + root.uptimeText; color: Appearance.textSecondary; font.pixelSize: 12 }
                KButton { text: "Settings"; onClicked: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-caelestia-settings"]); root.controller.close(); } }
            }
        }
    }

    // ================= TAB 3: WEATHER =================
    ColumnLayout {
        visible: root.tab === 3
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        KCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 150
            Layout.minimumHeight: 150
            Layout.maximumHeight: 150
            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 20
                Text { text: "wb_sunny"; font.family: "Material Symbols Rounded"; font.pixelSize: 48; color: root.controller.accent }
                ColumnLayout {
                    spacing: 4
                    KText {
                        text: root.wxReady ? (root.wx.current.temperature + "°C · " + root.wx.current.condition) : "Weather unavailable"
                        font.pixelSize: 24; font.bold: true; color: root.controller.accent
                    }
                    KText {
                        text: root.wxReady ? (root.wx.location.name + "  ·  Feels like " + root.wx.current.feels_like + "°C") : ""
                        color: Appearance.textSecondary; font.pixelSize: 12
                    }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    spacing: 4
                    KText { text: root.wxReady ? ("Humidity: " + root.wx.current.humidity + "%") : ""; font.pixelSize: 12 }
                    KText { text: root.wxReady ? ("Wind: " + root.wx.current.wind_speed + " " + root.wx.units.wind) : ""; font.pixelSize: 12 }
                    KButton { text: "Desktop Widget"; implicitHeight: 30; onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/miku-weather-widget"]) }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            Repeater {
                model: root.wxReady ? root.wx.hourly.slice(0, 6) : []
                KCard {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        KText { Layout.alignment: Qt.AlignHCenter; text: modelData.time.slice(11, 16); font.pixelSize: 11; color: Appearance.textSecondary }
                        KText { Layout.alignment: Qt.AlignHCenter; text: modelData.temperature + "°"; font.pixelSize: 20; font.bold: true; color: root.controller.accent }
                        KText { Layout.alignment: Qt.AlignHCenter; text: "rain " + modelData.precipitation_chance + "%"; font.pixelSize: 10; color: Appearance.textSecondary }
                    }
                }
            }
        }
    }

    component CircleImage: Item {
        id: ci
        property int size: 72
        property color borderColor: Appearance.accent
        property url source: ""
        signal clicked()
        implicitWidth: size
        implicitHeight: size
        Layout.preferredWidth: size
        Layout.preferredHeight: size

        Rectangle {
            id: maskShape
            anchors.fill: parent
            anchors.margins: 3
            radius: width / 2
            visible: false
            layer.enabled: true
        }
        Image {
            id: img
            anchors.fill: parent
            anchors.margins: 3
            source: ci.source
            sourceSize: Qt.size(ci.size * 2, ci.size * 2)
            mipmap: true
            smooth: true
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        MultiEffect {
            anchors.fill: img
            source: img
            maskEnabled: true
            maskSource: maskShape
            autoPaddingEnabled: false
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: ci.borderColor
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: ci.clicked()
        }
    }

    component GaugeArc: Canvas {
        id: g
        property real ratio: 0
        property string label: ""
        property color accent: Appearance.accent
        property int size: 42
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: size
        implicitHeight: size
        onRatioChanged: requestPaint()
        onAccentChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const cx = width / 2, cy = height / 2, r = Math.min(cx, cy) - 4;
            ctx.lineWidth = 4;
            ctx.lineCap = "round";
            ctx.strokeStyle = Appearance.outline;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.stroke();
            ctx.strokeStyle = g.accent;
            ctx.beginPath();
            ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.max(0.02, g.ratio));
            ctx.stroke();
        }
        KText {
            anchors.centerIn: parent
            text: g.label
            font.pixelSize: g.size > 48 ? 11 : 9
            font.bold: true
        }
    }
}
