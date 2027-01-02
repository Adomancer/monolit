import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/barlayout.mjs" as Layout

// The parts of the bar in four columns. Drag one, or move the focused one with the arrow keys.
Item {
    id: root
    property string value
    property string carried                 // the part under the pointer
    property int overColumn: -1
    property int overRow: 0
    signal arranged(layout: string)
    readonly property var layout: Layout.parse(value)
    readonly property int column: (width - Metrics.s * 3) / 4
    readonly property int pitch: Metrics.module + Metrics.xs
    readonly property int most: Math.max(4, ...Layout.SECTIONS.map(s => layout[s].length)) + (carried ? 1 : 0)
    readonly property int head: Metrics.module
    implicitHeight: head + most * pitch

    Repeater {
        model: Layout.SECTIONS
        Rectangle {
            required property string modelData
            required property int index
            x: index * (root.column + Metrics.s)
            width: root.column
            height: root.height
            radius: Metrics.radiusControl
            color: root.overColumn === index ? Colors.lift(Colors.ink) : Colors.ink
            Label { x: Metrics.m; width: parent.width - Metrics.m - Metrics.xs; elide: Text.ElideRight; height: root.head; verticalAlignment: Text.AlignVCenter; text: I18n.t(`section.${parent.modelData}`); color: Colors.muted; strong: true }
        }
    }
    // Where it would land.
    Rectangle {
        visible: root.overColumn >= 0
        x: root.overColumn * (root.column + Metrics.s) + Metrics.s
        y: root.head + root.overRow * root.pitch - Metrics.xs
        width: root.column - Metrics.s * 2
        height: Metrics.xs
        radius: Metrics.pill(height)
        color: Colors.accent
    }
    Repeater {
        model: Layout.PARTS
        Press {
            id: chip
            required property string modelData
            readonly property int at: Layout.SECTIONS.findIndex(s => root.layout[s].includes(modelData))
            readonly property int row: root.layout[Layout.SECTIONS[at]].indexOf(modelData)
            readonly property bool off: at === 3
            property point pull
            z: hand.pressed ? 2 : 1
            x: at * (root.column + Metrics.s) + Metrics.xs + pull.x
            y: root.head + row * root.pitch + pull.y
            width: root.column - Metrics.xs * 2
            height: Metrics.module
            radius: Metrics.inside(Metrics.radiusControl, Metrics.xs)
            name: I18n.t(`part.${modelData}`)
            base: hand.pressed ? Colors.accent : Colors.lift(Colors.inkRaised)
            Behavior on x { enabled: !hand.pressed; Move {} }
            Behavior on y { enabled: !hand.pressed; Move {} }
            Label { anchors { left: parent.left; right: parent.right; leftMargin: Metrics.m; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter } text: chip.name; elide: Text.ElideRight; strong: !chip.off; color: hand.pressed ? Colors.accentInk : chip.off ? Colors.muted : Colors.paper }

            function nudge(dx: int, dy: int): void { root.arranged(Layout.nudge(root.value, modelData, dx, dy)); }
            Keys.onLeftPressed: nudge(-1, 0)
            Keys.onRightPressed: nudge(1, 0)
            Keys.onUpPressed: nudge(0, -1)
            Keys.onDownPressed: nudge(0, 1)
            MouseArea {
                id: hand
                anchors.fill: parent
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property point from
                onPressed: mouse => { from = mapToItem(root, mouse.x, mouse.y); chip.pointed = true; chip.forceActiveFocus(Qt.MouseFocusReason); }
                onPositionChanged: mouse => {
                    const p = mapToItem(root, mouse.x, mouse.y);
                    chip.pull = Qt.point(p.x - from.x, p.y - from.y);
                    root.carried = chip.modelData;
                    const c = Math.max(0, Math.min(3, Math.floor(p.x / (root.column + Metrics.s))));
                    const others = root.layout[Layout.SECTIONS[c]].length;
                    root.overColumn = c;
                    root.overRow = Math.max(0, Math.min(others, Math.round((p.y - root.head) / root.pitch)));
                }
                function drop(keep: bool): void {
                    const c = root.overColumn, moved = root.carried !== "";
                    // Taking it out first shifts what lies below it in the same column.
                    const row = root.overRow - (c === chip.at && root.overRow > chip.row ? 1 : 0);
                    root.carried = "";
                    root.overColumn = -1;
                    chip.pull = Qt.point(0, 0);
                    if (keep && moved) root.arranged(Layout.place(root.value, chip.modelData, Layout.SECTIONS[c], row));
                }
                onReleased: drop(true)
                onCanceled: drop(false)
            }
        }
    }
}
