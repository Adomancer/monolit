import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// Asks whether a monitor may stay as it is now. In the middle of that monitor, on top of everything:
// after a new scale the settings window itself may reach over the edge.
PanelWindow {
    id: root
    screen: Quickshell.screens.find(s => s.name === Displays.pending?.name) ?? Quickshell.screens[0]
    implicitWidth: Math.min(Metrics.panel, screen?.width ?? Metrics.panel)
    implicitHeight: card.height
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-keep"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Stone {
        id: card
        width: parent.width
        height: words.height + Metrics.edge + answers.height + Metrics.edge * 2
        radius: Metrics.radiusSlab
        color: Colors.ink
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Displays.revert()
        Column {
            id: words
            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: Metrics.l; rightMargin: Metrics.l; topMargin: Metrics.edge }
            topPadding: Metrics.s
            bottomPadding: Metrics.s
            spacing: Metrics.xs
            Label { width: parent.width; text: I18n.t("displays.keepAsk"); strong: true; font.pixelSize: Fonts.title; elide: Text.ElideRight }
            Label { width: parent.width; text: I18n.t("displays.keepHint", Displays.left); color: Colors.muted; elide: Text.ElideRight }
        }
        Row {
            id: answers
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.edge }
            spacing: Metrics.s
            component Answer: Press {
                id: answer
                property bool main: false
                width: (parent.width - Metrics.s) / 2
                height: Metrics.module + Metrics.s
                radius: Math.min(card.inner(Metrics.edge), height / 2)
                base: main ? Colors.accent : Colors.inkRaised
                Label { anchors.centerIn: parent; text: answer.name; strong: true; color: answer.main ? Colors.accentInk : Colors.paper }
            }
            Answer { name: I18n.t("displays.revert"); onClicked: Displays.revert() }
            Answer { main: true; name: I18n.t("displays.keep"); onClicked: Displays.keep() }
        }
    }
    // A line around it, so it stands off the settings window.
    Rectangle { objectName: "ring"; anchors.fill: card; radius: card.corner; color: "transparent"; border { width: 1; color: Colors.lift(Colors.inkRaised) } }
    Watched { name: "keep" }
}
