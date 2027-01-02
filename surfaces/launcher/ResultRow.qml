import QtQuick
import qs.components
import qs.theme

// One result: icon, name, what it is. Every row is the same height, so nothing can run into anything.
Stone {
    id: root
    required property var modelData
    property bool current: false
    readonly property color ink: current ? Colors.accentInk : Colors.paper
    signal picked
    signal pointed
    width: Metrics.inner
    height: Metrics.row
    radius: Math.min(Metrics.radiusRow, height / 2)
    color: current ? Colors.accent : Colors.row
    Accessible.role: Accessible.ListItem
    Accessible.name: modelData.name

    Picture { id: image; item: root.modelData; ink: root.ink; size: Metrics.xl; anchors { left: parent.left; leftMargin: Metrics.snug; verticalCenter: parent.verticalCenter } }
    Label {
        id: name
        anchors { left: image.right; leftMargin: Metrics.snug; verticalCenter: parent.verticalCenter }
        width: Math.min(implicitWidth, detail.text ? (root.width - x) * .62 : root.width - x - Metrics.rowInset)
        text: root.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.ink; strong: true
    }
    Label {
        id: detail
        anchors { left: name.right; leftMargin: Metrics.m; right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter }
        horizontalAlignment: Text.AlignRight
        text: root.modelData.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.current ? root.ink : Colors.muted
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        // Only real movement selects, so opening the panel under the pointer changes nothing.
        property point last: Qt.point(-1, -1)
        onPositionChanged: mouse => {
            const here = mapToGlobal(mouse.x, mouse.y);
            if (last.x >= 0 && (here.x !== last.x || here.y !== last.y)) root.pointed();
            last = here;
        }
        onExited: last = Qt.point(-1, -1)
        onClicked: root.picked()
    }
}
