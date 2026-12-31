import QtQuick
import qs.components
import qs.theme

// What the best match and the rows share: selection colour and pointer handling.
Stone {
    id: root
    required property var modelData
    property bool current: false
    property color ground: Colors.block
    readonly property color ink: current ? Colors.onAccent : Colors.paper
    signal picked
    signal pointed

    color: current ? Colors.accent : ground
    Accessible.role: Accessible.ListItem
    Accessible.name: modelData.name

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
