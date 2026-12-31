import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import qs.widgets
import "../../logic/layout.mjs" as Logic

// A full-screen working copy of the desktop or the lock screen.
PanelWindow {
    id: root
    screen: Quickshell.screens.find(s => s.name === Editor.monitor) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Colors.ink
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-editor"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property var live: ({})
    property var guides: ({ x: [], y: [] })
    readonly property bool dragging: Object.keys(live).length > 0
    readonly property rect area: canvas.area
    readonly property int cell: Metrics.module
    function rectOf(w: var): var { return Logic.rect(w, area.width, area.height, cell); }
    readonly property var chosen: Editor.current ? rectOf(Editor.current) : null

    // Shows where the widget would land; nothing is stored until the pointer lets go.
    function preview(widget: var, x: real, y: real, w: real, h: real): var {
        const placed = Logic.place(widget, x, y, w, h, area.width, area.height, cell), r = rectOf(placed);
        live = { [widget.id]: r };
        guides = Logic.guides(r, Editor.widgets.filter(o => o.id !== widget.id).map(rectOf), area.width, area.height);
        return placed;
    }
    function drop(placed: var): void { live = ({}); guides = { x: [], y: [] }; if (placed) Editor.replace(placed); }
    function shift(dx: int, dy: int, grow: bool): void {
        const w = Editor.current;
        if (!w) return;
        const r = rectOf(w), c = cell;
        Editor.replace(grow ? Logic.place(w, r.x, r.y, r.w + dx * c, r.h + dy * c, area.width, area.height, c) : Logic.place(w, r.x + dx * c, r.y + dy * c, r.w, r.h, area.width, area.height, c));
    }

    FocusScope {
        id: desk
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: event => {
            const ctrl = event.modifiers & Qt.ControlModifier, shift = event.modifiers & Qt.ShiftModifier;
            const arrows = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[event.key];
            event.accepted = true;
            if (arrows) root.shift(arrows[0], arrows[1], !!shift);
            else if (event.key === Qt.Key_Escape) { if (Editor.selected) Editor.selected = ""; else Editor.cancel(); }
            else if (event.key === Qt.Key_Tab) Editor.next(1);
            else if (event.key === Qt.Key_Backtab) Editor.next(-1);
            else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) Editor.remove();
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) Editor.save();
            else if (ctrl && event.key === Qt.Key_Z) { if (shift) Editor.redo(); else Editor.undo(); }
            else if (ctrl && event.key === Qt.Key_Y) Editor.redo();
            else if (ctrl && event.key === Qt.Key_D) Editor.duplicate();
            else event.accepted = false;
        }

        Image { id: picture; anchors.fill: parent; source: Paths.url(Wallpapers.shown); sourceSize: Qt.size(width, height); fillMode: Image.PreserveAspectCrop }
        Rectangle { visible: Editor.place === "lock"; anchors.fill: parent; color: Qt.alpha(Colors.ink, .5) }
        WidgetCanvas { id: canvas; anchors.fill: parent; widgets: Editor.widgets; sample: true; locked: Editor.place === "lock"; live: root.live }
        TapHandler { onTapped: { Editor.selected = ""; desk.forceActiveFocus(); } }

        Item {
            id: field
            x: root.area.x; y: root.area.y; width: root.area.width; height: root.area.height
            // The grid shows only while something moves.
            Repeater { model: root.dragging ? Math.floor(root.area.width / root.cell) : 0; Rectangle { required property int index; x: index * root.cell; width: 1; height: field.height; color: Qt.alpha(Colors.paper, .15) } }
            Repeater { model: root.dragging ? Math.floor(root.area.height / root.cell) : 0; Rectangle { required property int index; y: index * root.cell; height: 1; width: field.width; color: Qt.alpha(Colors.paper, .15) } }
            Repeater { model: root.guides.x; Rectangle { required property real modelData; x: modelData; width: Metrics.hair; height: field.height; color: Colors.accent } }
            Repeater { model: root.guides.y; Rectangle { required property real modelData; y: modelData; height: Metrics.hair; width: field.width; color: Colors.accent } }

            Repeater {
                model: ScriptModel { values: Editor.widgets.map(w => w.id) }
                Item {
                    id: frame
                    required property string modelData
                    readonly property var info: Editor.widgets.find(w => w.id === modelData) ?? null
                    readonly property var place: info ? root.live[modelData] ?? root.rectOf(info) : { x: 0, y: 0, w: 1, h: 1 }
                    readonly property bool chosen: Editor.selected === modelData
                    x: place.x; y: place.y; width: place.w; height: place.h
                    z: chosen ? 1 : 0

                    Rectangle {
                        anchors { fill: parent; margins: Metrics.gap / 2 - Metrics.ring }
                        visible: frame.chosen || body.containsMouse
                        color: "transparent"
                        radius: Metrics.radiusSlab > 0 ? Math.min(Metrics.radiusSlab, (frame.height - Metrics.gap) / 2) + Metrics.ring : 0
                        border { width: Metrics.ring; color: frame.chosen ? Colors.accent : Colors.paper }
                    }
                    MouseArea {
                        id: body
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property point from
                        property var at
                        property var placed: null
                        onPressed: mouse => { desk.forceActiveFocus(); Editor.selected = frame.modelData; from = mapToItem(desk, mouse.x, mouse.y); at = frame.place; placed = null; }
                        onPositionChanged: mouse => {
                            if (!pressed) return;
                            const p = mapToItem(desk, mouse.x, mouse.y);
                            if (placed || Math.abs(p.x - from.x) + Math.abs(p.y - from.y) > Metrics.s) placed = root.preview(frame.info, at.x + p.x - from.x, at.y + p.y - from.y, at.w, at.h);
                        }
                        onReleased: root.drop(placed)
                        onCanceled: root.drop(null)
                    }
                    Repeater {
                        model: [[0, 0], [1, 0], [0, 1], [1, 1]]
                        Rectangle {
                            id: corner
                            objectName: "ring"
                            required property var modelData
                            visible: frame.chosen
                            width: Metrics.m; height: Metrics.m
                            x: modelData[0] ? frame.width - width : 0
                            y: modelData[1] ? frame.height - height : 0
                            radius: width / 2
                            color: Colors.accent
                            MouseArea {
                                anchors { fill: parent; margins: -Metrics.s }
                                cursorShape: corner.modelData[0] === corner.modelData[1] ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                                property point from
                                property var at
                                property var placed: null
                                onPressed: mouse => { desk.forceActiveFocus(); from = mapToItem(desk, mouse.x, mouse.y); at = frame.place; placed = null; }
                                onPositionChanged: mouse => {
                                    const p = mapToItem(desk, mouse.x, mouse.y), [right, bottom] = corner.modelData, min = Logic.TYPES[frame.info.type].min;
                                    const w = Math.max(min[0] * root.cell, at.w + (p.x - from.x) * (right ? 1 : -1)), h = Math.max(min[1] * root.cell, at.h + (p.y - from.y) * (bottom ? 1 : -1));
                                    placed = root.preview(frame.info, right ? at.x : at.x + at.w - w, bottom ? at.y : at.y + at.h - h, w, h);
                                }
                                onReleased: root.drop(placed)
                                onCanceled: root.drop(null)
                            }
                        }
                    }
                }
            }
        }

        // The tools keep out of the way: hidden while dragging, and on the side away from the chosen widget.
        Rectangle {
            id: tools
            readonly property bool atLeft: !!root.chosen && root.chosen.x + root.chosen.w / 2 > root.area.width / 2
            readonly property bool away: root.dragging
            z: 2
            width: Metrics.module * 10
            readonly property int edge: Metrics.desk
            y: edge
            height: parent.height - edge * 2
            color: Colors.ink
            radius: Metrics.radiusSlab
            x: atLeft ? (away ? -width : edge) : (away ? root.width : root.width - width - edge)
            Behavior on x { Move { duration: Motion.page } }
            MouseArea { anchors.fill: parent }
            EditorTools { anchors { fill: parent; margins: Metrics.edge } corner: Metrics.inside(tools.radius, Metrics.edge); onDone: desk.forceActiveFocus() }
        }
    }
    Watched { name: "editor" }
}
