import QtQuick
Item { id: root; property color surfaceColor: "#E6FFFD"; property color outlineColor: "#97E8E0"; property real radius: 14
Rectangle { anchors.fill: parent; radius: root.radius; color: root.surfaceColor; border.width: 1; border.color: root.outlineColor } }
