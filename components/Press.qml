import QtQuick
import qs.theme

// Base for everything clickable: hover lifts it, keyboard focus rings it, Enter and Space press it.
Stone {
    id: root
    property string name
    property color base: Colors.block
    property bool pointed: false        // focused by a click, which needs no ring
    readonly property bool hovered: hover.hovered
    signal clicked

    implicitWidth: 0
    color: enabled && hovered ? Colors.lift(base) : base
    activeFocusOnTab: enabled
    onActiveFocusChanged: if (!activeFocus) pointed = false
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()

    HoverHandler { id: hover; enabled: root.enabled }
    TapHandler { onTapped: { root.pointed = true; root.forceActiveFocus(Qt.MouseFocusReason); root.clicked(); } }
    FocusRing { visible: root.enabled && root.activeFocus && !root.pointed }
}
