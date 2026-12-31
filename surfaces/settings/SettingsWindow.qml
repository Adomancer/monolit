import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.surfaces.panels
import qs.theme
import "../../logic/settings.mjs" as Logic

// Every option, in a normal window. Changes apply at once.
FloatingWindow {
    id: root
    property int group: 0
    readonly property var chosen: Logic.GROUPS[group]
    readonly property string query: search.text.trim()
    readonly property int side: Metrics.module * 7
    readonly property int wide: width - side - edge * 3
    readonly property int edge: Math.max(Metrics.pad, Metrics.gap)
    // What the page lists: the sections of a group, or everything that fits the search.
    readonly property var sections: query
        ? Logic.find(query, I18n.t).map(g => ({ title: I18n.t(`settings.${g.id}`), items: g.items }))
        : chosen.sections.map(s => ({ title: I18n.t(`head.${s.id}`), items: s.items }))
    readonly property var touched: query ? [] : Logic.items(chosen).filter(i => Config.values && Config.changed(i.key)).map(i => i.key)
    title: "Monolit"
    color: Colors.ink
    implicitWidth: Metrics.module * 28
    implicitHeight: Metrics.module * 19
    minimumSize: Qt.size(Metrics.module * 20, Metrics.module * 10)
    onVisibleChanged: if (!visible) Settings.active = false

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Settings.active = false
        Keys.onPressed: event => { if (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier) { search.focusInput(); event.accepted = true; } }
        Column {
            x: root.edge
            y: root.edge
            width: root.side
            spacing: Metrics.xs
            Field { id: search; implicitWidth: root.side; icon: "search"; placeholder: I18n.t("launcher.search"); onCancelled: if (text) text = ""; else Settings.active = false }
            Item { width: root.side; height: Metrics.s }
            Repeater {
                model: Logic.GROUPS
                ListRow { required property var modelData; required property int index; implicitWidth: root.side; implicitHeight: Metrics.module + Metrics.s; icon: modelData.icon; name: I18n.t(`settings.${modelData.id}`); on: !root.query && root.group === index; onClicked: { search.text = ""; root.group = index; } }
            }
        }
        Item {
            x: root.side + root.edge * 2
            width: root.wide
            y: root.edge
            height: parent.height - y
            Page {
                id: page
                Connections { target: root; function onGroupChanged(): void { page.contentY = 0; } function onQueryChanged(): void { page.contentY = 0; } }
                Heading {
                    width: root.wide
                    text: root.query || I18n.t(`settings.${root.chosen.id}`)
                    action: root.touched.length ? I18n.t("settings.resetPage") : ""
                    onClicked: Config.reset(root.touched)
                }
                Note { width: root.wide; visible: Config.problem; text: Config.problem; color: Colors.danger }
                Note { width: root.wide; visible: root.sections.length === 0; text: I18n.t("launcher.none") }
                Repeater {
                    model: root.sections
                    Column {
                        id: section
                        required property var modelData
                        width: root.wide
                        spacing: Metrics.xs
                        Label { leftPadding: Metrics.inset; topPadding: Metrics.s; bottomPadding: Metrics.xs; text: section.modelData.title; strong: true; color: Colors.muted }
                        Repeater {
                            model: section.modelData.items
                            SettingRow { required property var modelData; width: root.wide; item: modelData }
                        }
                    }
                }
                Row {
                    visible: !root.query && root.chosen.id === "desktop"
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
