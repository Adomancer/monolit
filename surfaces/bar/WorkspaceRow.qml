import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Numbers on the module grid. The accent block slides under the active one, which is two modules wide.
Item {
    id: root
    required property ShellScreen screen
    readonly property var cells: Workspaces.cells(screen)
    readonly property int activeIndex: Math.max(0, cells.findIndex(c => c.state === "active"))
    function cellX(i: int): int { return (i + (i > activeIndex ? 1 : 0)) * Metrics.module; }

    implicitWidth: (cells.length + 1) * Metrics.module
    implicitHeight: Metrics.module

    Rectangle {
        width: Metrics.module * 2
        height: Metrics.module
        x: root.activeIndex * Metrics.module
        color: Colors.accent
        Behavior on x { Move {} }
    }
    Repeater {
        // Keyed by position, so a state change does not rebuild the row.
        model: root.cells.length
        Rectangle {
            id: cell
            required property int index
            readonly property var info: root.cells[index] ?? { id: 0, state: "empty" }
            readonly property bool active: info.state === "active"
            x: root.cellX(index)
            width: active ? Metrics.module * 2 : Metrics.module
            height: Metrics.module
            color: info.state === "urgent" ? Colors.paper : "transparent"
            Behavior on x { Move {} }
            Accessible.role: Accessible.Button
            Accessible.name: `${info.id}`

            Display {
                anchors.centerIn: parent
                text: cell.info.id
                color: cell.active ? Colors.onAccent : cell.info.state === "urgent" ? Colors.ink : cell.info.state === "used" || hover.hovered ? Colors.paper : Colors.muted
            }
            HoverHandler { id: hover }
            TapHandler { onTapped: Workspaces.go(cell.info.id) }
        }
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real rest: 0
        onWheel: event => {
            rest -= event.angleDelta.y / 120;
            const whole = Math.trunc(rest);
            if (whole) { rest -= whole; Workspaces.scroll(root.screen, whole); }
        }
    }
}
