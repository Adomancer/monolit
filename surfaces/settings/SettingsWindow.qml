import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.surfaces.panels
import qs.theme
import "../../logic/settings.mjs" as Logic
import "../../logic/config.mjs" as Schema

// Every option, in a normal window. Changes apply at once.
FloatingWindow {
    id: root
    property int group: 0
    readonly property int side: Metrics.module * 7
    readonly property int wide: width - side - edge * 3
    readonly property int edge: Math.max(Metrics.pad, Metrics.gap)
    title: "Monolit"
    color: Colors.ink
    implicitWidth: Metrics.module * 24
    implicitHeight: Metrics.module * 17
    minimumSize: Qt.size(Metrics.module * 18, Metrics.module * 10)
    onVisibleChanged: if (!visible) Settings.active = false

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Settings.active = false
        Column {
            x: root.edge
            y: root.edge
            width: root.side
            spacing: Metrics.xs
            Repeater {
                model: Logic.GROUPS
                ListRow { required property var modelData; required property int index; implicitWidth: root.side; icon: modelData.icon; name: I18n.t(`settings.${modelData.id}`); on: root.group === index; onClicked: root.group = index }
            }
        }
        Item {
            x: root.side + root.edge * 2
            width: root.wide
            y: root.edge
            height: parent.height - y
            Page {
                Heading { width: root.wide; text: I18n.t(`settings.${Logic.GROUPS[root.group].id}`) }
                Note { width: root.wide; visible: Config.problem; text: Config.problem; color: Colors.danger }
                Repeater {
                    model: Logic.GROUPS[root.group].items
                    SettingRow { required property var modelData; width: root.wide; item: modelData }
                }
                Row {
                    visible: Logic.GROUPS[root.group].id === "look"
                    spacing: Metrics.gap
                    component Go: ListRow { ground: Colors.inkRaised; implicitWidth: (root.wide - Metrics.gap * 2) / 3 }
                    Go { icon: "image"; name: I18n.t("settings.wallpaper"); onClicked: Panels.open("wallpaper") }
                    Go { icon: "layout"; name: I18n.t("editor.desktop"); onClicked: Editor.open("desktop") }
                    Go { icon: "lock"; name: I18n.t("editor.lock"); onClicked: Editor.open("lock") }
                }
            }
        }
    }
}
