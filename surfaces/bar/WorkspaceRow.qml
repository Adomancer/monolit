import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Numbers on a grid; the active one is two cells wide. On a loose stone the accent shape stretches
// to the new number, then lets go of the old one.
Item {
    id: root
    required property ShellScreen screen
    readonly property var cells: Workspaces.cells(screen)
    readonly property int activeIndex: Math.max(0, cells.findIndex(c => c.state === "active"))
    readonly property int cell: Metrics.cell
    readonly property bool dots: Config.values["bar.marks"] === "dots"
    readonly property int wide: cell * 2
    function cellX(i: int): int { return i * cell + (i > activeIndex ? wide - cell : 0); }

    implicitWidth: cells.length * cell + wide - cell
    implicitHeight: Metrics.bar

    Rectangle {
        id: mark
        property real fast: root.activeIndex * root.cell
        property real slow: root.activeIndex * root.cell
        Behavior on fast { Move { duration: Motion.page } }
        Behavior on slow { Move { duration: Metrics.loose ? Motion.stretch : Motion.page } }
        x: Math.min(fast, slow)
        y: Metrics.barPad
        width: root.wide + Math.abs(fast - slow)
        height: root.cell
        radius: Metrics.radiusCell
        color: Colors.accent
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
            y: Metrics.barPad
            width: active ? root.wide : root.cell
            height: root.cell
            radius: Metrics.radiusCell
            color: info.state === "urgent" ? Colors.paper : hover.hovered && !active ? Colors.lift("transparent") : "transparent"
            Behavior on x { Move {} }
            Accessible.role: Accessible.Button
            Accessible.name: `${info.id}`

            Display {
                anchors.centerIn: parent
                visible: !root.dots
                text: cell.info.id
                font.pixelSize: Metrics.fused && cell.active ? Fonts.clock : Fonts.bar
                color: cell.active ? Colors.onAccent : cell.info.state === "urgent" ? Colors.ink : cell.info.state === "used" || hover.hovered ? Colors.paper : Colors.muted
            }
            Rectangle { visible: root.dots && !cell.active; anchors.centerIn: parent; width: Metrics.s; height: width; radius: width / 2; color: cell.info.state === "urgent" ? Colors.ink : cell.info.state === "used" ? Colors.paper : Colors.muted }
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
