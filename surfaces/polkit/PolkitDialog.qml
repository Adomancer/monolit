import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// A panel on the right that asks for the password. It stays until it is answered or cancelled.
PanelWindow {
    id: root
    property var flow: Polkit.flow
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    readonly property int spill: Metrics.fused ? Metrics.radiusSlab : Metrics.margin
    anchors { top: true; right: true; bottom: true }
    implicitWidth: Metrics.panel + Metrics.margin + spill
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-polkit"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // Carved, it drops out of the bar; otherwise it slides in from the side.
    Item {
        id: slab
        property real away: 1
        readonly property int pad: Metrics.pad
        readonly property int above: Metrics.fused ? Metrics.xs : pad
        Component.onCompleted: away = 0
        Behavior on away { Move { duration: Motion.enter } }
        x: root.spill + (Metrics.fused ? 0 : Math.round(away * root.width))
        y: Metrics.margin - (Metrics.fused ? Math.round(away * height) : 0)
        width: Metrics.panel
        height: form.height + above + pad
        Backing { shown: slab.height * (1 - slab.away) }
        Column {
            id: form
            x: slab.pad
            y: slab.above
            spacing: Metrics.gap
            Stone { color: Colors.accent; height: Metrics.block; GiantText { anchors { fill: parent; margins: Metrics.inset } text: I18n.t("polkit.title"); color: Colors.onAccent; alignY: .5 } }
            Group {
                Note { text: root.flow?.message ?? ""; textFormat: Text.PlainText; color: Colors.paper }
                Field {
                    id: field
                    inside: true
                    secret: !(root.flow?.responseVisible ?? false)
                    placeholder: I18n.t("network.password")
                    enabled: root.flow?.isResponseRequired ?? false
                    Component.onCompleted: focusInput()
                    onEnabledChanged: if (enabled) focusInput()
                    onAccepted: value => { root.flow.submit(value); text = ""; }
                    onCancelled: root.flow?.cancelAuthenticationRequest()
                }
                Note { visible: text; text: root.flow?.supplementaryMessage || (root.flow?.failed ? I18n.t("lock.wrong") : ""); textFormat: Text.PlainText; color: Colors.danger }
                Note { text: root.flow?.actionId ?? ""; font.pixelSize: Fonts.small }
            }
            Row {
                spacing: Metrics.gap
                component Answer: ListRow { implicitWidth: Metrics.half; ground: Colors.block }
                Answer { name: I18n.t("editor.cancel"); icon: "close"; onClicked: root.flow?.cancelAuthenticationRequest() }
                Answer { name: I18n.t("polkit.allow"); icon: "check"; on: true; onClicked: field.accepted(field.text) }
            }
        }
    }
    Watched { name: "polkit" }
}
