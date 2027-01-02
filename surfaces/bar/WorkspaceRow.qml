import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Numbers on a grid, or dots. The active number lies on a shape a little wider than its cell; the active
// dot is a short line as thin as the other dots. On a loose stone the accent shape stretches
// to the new number, then lets go of the old one.
Item {
    id: root
    required property ShellScreen screen
    readonly property var cells: Workspaces.cells(screen)
    readonly property int activeIndex: Math.max(0, cells.findIndex(c => c.state === "active"))
    readonly property int cell: Metrics.cell
    readonly property bool dots: Config.values["bar.marks"] === "dots"
    readonly property int wide: dots ? cell : Math.round(cell * 1.25)
    readonly property int markWidth: dots ? Metrics.s * 3 : wide
    readonly property int markHeight: dots ? Metrics.s : cell - Metrics.s
    function middle(size: real): int { return Math.round((cell - size) / 2); }
    function cellX(i: int): int { return i * cell + (i > activeIndex ? wide - cell : 0); }

    implicitWidth: cells.length * cell + wide - cell
    implicitHeight: Metrics.bar

    Rectangle {
        id: mark
        property real fast: root.activeIndex * root.cell
        property real slow: root.activeIndex * root.cell
        Behavior on fast { Move { duration: Motion.page } }
        Behavior on slow { Move { duration: Metrics.loose ? Motion.stretch : Motion.page } }
        x: Math.min(fast, slow) + (root.wide - root.markWidth) / 2
        y: Metrics.barPad + root.middle(height)
        width: root.markWidth + Math.abs(fast - slow)
        height: root.markHeight
        radius: root.dots ? Metrics.pill(height) : Metrics.inside(Metrics.radiusCell, Metrics.xs)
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
                font.pixelSize: Fonts.bar
                color: cell.active ? Colors.accentInk : cell.info.state === "urgent" ? Colors.ink : cell.info.state === "used" || hover.hovered ? Colors.paper : Colors.muted
            }
            Rectangle { visible: root.dots && !cell.active; x: root.middle(width); y: root.middle(height); width: Metrics.s; height: width; radius: width / 2; color: cell.info.state === "urgent" ? Colors.ink : cell.info.state === "used" ? Colors.paper : Colors.muted }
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
