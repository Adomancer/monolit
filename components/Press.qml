import QtQuick
import qs.theme

// Base for everything clickable: hover, keyboard focus, Enter and Space.
Rectangle {
    id: root
    property string name
    property color base: Colors.inkRaised
    readonly property bool hovered: hover.hovered
    signal clicked

    color: base
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()

    HoverHandler { id: hover; enabled: root.enabled }
    TapHandler { onTapped: { root.forceActiveFocus(Qt.MouseFocusReason); root.clicked(); } }
    Rectangle {
        // The edge marker shows both hover and keyboard focus.
        z: 1
        visible: root.enabled && (root.hovered || root.activeFocus)
        width: Metrics.xs
        height: parent.height
        color: Colors.paper
    }
}
