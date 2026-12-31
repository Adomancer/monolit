import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// A slab on the right that asks for the password. It stays until it is answered or cancelled.
PanelWindow {
    id: root
    property var flow: Polkit.flow
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; right: true; bottom: true }
    implicitWidth: Metrics.panel
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-polkit"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
        id: slab
        width: parent.width
        height: parent.height
        color: Colors.ink
        Move { target: slab; property: "x"; from: Metrics.panel; to: 0; duration: Motion.enter; running: true }
        Column {
            width: parent.width
            spacing: Metrics.gap
            Item { width: parent.width; height: Metrics.block; GiantText { anchors { fill: parent; margins: Metrics.l } text: I18n.t("polkit.title"); alignY: 1 } }
            Note { text: root.flow?.message ?? ""; textFormat: Text.PlainText; color: Colors.paper }
            Field {
                id: field
                secret: !(root.flow?.responseVisible ?? false)
                placeholder: I18n.t("network.password")
                enabled: root.flow?.isResponseRequired ?? false
                Component.onCompleted: focusInput()
                onEnabledChanged: if (enabled) focusInput()
                onAccepted: value => { root.flow.submit(value); text = ""; }
                onCancelled: root.flow?.cancelAuthenticationRequest()
            }
            Note { visible: text; text: root.flow?.supplementaryMessage || (root.flow?.failed ? I18n.t("lock.wrong") : ""); textFormat: Text.PlainText; color: Colors.danger }
            Row {
                spacing: Metrics.gap
                ListRow { implicitWidth: (Metrics.panel - Metrics.gap) / 2; name: I18n.t("editor.cancel"); icon: "close"; onClicked: root.flow?.cancelAuthenticationRequest() }
                ListRow { implicitWidth: (Metrics.panel - Metrics.gap) / 2; name: I18n.t("polkit.allow"); icon: "check"; on: true; onClicked: field.accepted(field.text) }
            }
            Note { text: root.flow?.actionId ?? ""; font.pixelSize: Fonts.small }
        }
    }
}
