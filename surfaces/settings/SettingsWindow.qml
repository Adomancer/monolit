import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.services
import qs.surfaces.panels
import qs.theme
import "../../logic/settings.mjs" as Logic

// Every option, in a normal window. Changes apply at once.
FloatingWindow {
    id: root
    readonly property var chosen: Logic.GROUPS[Settings.group]
    readonly property string query: search.text.trim()
    readonly property int side: Metrics.module * 7
    readonly property int wide: width - side - edge * 3
    readonly property int edge: Metrics.edge
    // What the page lists: the sections of a group, or everything that fits the search.
    readonly property var sections: query
        ? Logic.find(query, I18n.t).map(g => ({ title: I18n.t(`settings.${g.id}`), items: g.items }))
        : chosen.sections.map(s => ({ title: I18n.t(`head.${s.id}`), items: s.items }))
    readonly property var touched: query ? [] : Logic.items(chosen).filter(i => Config.values && Config.changed(i.key)).map(i => i.key)
    title: "Monolit"
    color: Colors.ink
    implicitWidth: Math.min(Metrics.module * 28, room.width * .9)
    implicitHeight: Math.min(Metrics.module * 19, room.height * .85)
    minimumSize: Qt.size(Math.min(implicitWidth, Metrics.module * 20), Math.min(implicitHeight, Metrics.module * 10))
    readonly property var room: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    Component.onCompleted: Updates.look()
    onVisibleChanged: if (!visible) Settings.active = false
    readonly property string shape: screen ? `${screen.width}x${screen.height}` : ""
    property string opened
    onShapeChanged: if (!opened) opened = shape; else if (shape && shape !== opened) Settings.reopen()

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Settings.active = false
        // Ctrl with Page Up or Down goes through the pages.
        function turn(by: int): void { search.text = ""; Settings.group = (Settings.group + by + Logic.GROUPS.length) % Logic.GROUPS.length; }
        Keys.onPressed: event => { if (event.modifiers & Qt.ControlModifier && [Qt.Key_PageUp, Qt.Key_PageDown].includes(event.key)) { turn(event.key === Qt.Key_PageDown ? 1 : -1); event.accepted = true; } else if (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier) { search.focusInput(); event.accepted = true; } }
        Column {
            x: root.edge
            y: root.edge
            width: root.side
            spacing: Metrics.xs
            Field { id: search; implicitWidth: root.side; radius: Metrics.radiusCard; inside: true; icon: "search"; placeholder: I18n.t("launcher.search"); onCancelled: if (text) text = ""; else Settings.active = false }
            Item { width: root.side; height: Metrics.s }
            // On a small screen or at a large size there are more pages than fit.
            Flickable {
                id: pages
                width: root.side
                height: Math.min(contentHeight, root.height - root.edge * 2 - y)
                readonly property int spare: root.height - root.edge * 2 - y - contentHeight
                contentHeight: names.height
                clip: contentHeight > height
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds
                function show(): void {
                    const row = rows.itemAt(Settings.group);
                    if (row) contentY = Math.max(0, Math.min(row.y, Math.max(contentY, row.y + row.height - height)));
                }
                onHeightChanged: show()
                Connections { target: Settings; function onGroupChanged(): void { pages.show(); } }
                Column {
                    id: names
                    spacing: Metrics.xs
                    Repeater {
                        id: rows
                        model: Logic.GROUPS
                        ListRow {
                            id: row
                            required property var modelData
                            required property int index
                            implicitWidth: root.side
                            implicitHeight: Metrics.module + Metrics.s
                            radius: Metrics.radiusCard
                            ground: "transparent"
                            icon: modelData.icon
                            name: I18n.t(`settings.${modelData.id}`)
                            on: !root.query && Settings.group === index
                            onClicked: { search.text = ""; Settings.group = index; }
                            // A newer release is waiting.
                            Rectangle { visible: row.modelData.id === "updates" && Updates.available; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } width: Metrics.s; height: width; radius: Metrics.pill(height); color: row.on ? row.ink : Colors.accent }
                        }
                    }
                }
            }
        }
        Mark { visible: pages.spare >= height + Metrics.s; named: true; height: Fonts.icon; x: root.edge + Metrics.m; y: parent.height - root.edge - Metrics.s - height }
        Item {
            x: root.side + root.edge * 2
            width: root.wide
            y: root.edge
            height: parent.height - root.edge * 2
            Page {
                id: page
                edge: 0
                Connections { target: Settings; function onGroupChanged(): void { page.contentY = 0; } }
                Connections { target: root; function onQueryChanged(): void { page.contentY = 0; } }
                Item {
                    width: root.wide
                    height: Metrics.row
                    Display { anchors { left: parent.left; leftMargin: Metrics.m; right: again.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: root.query || I18n.t(`settings.${root.chosen.id}`); textFormat: Text.PlainText; font.pixelSize: Fonts.large; elide: Text.ElideRight }
                    Press {
                        id: again
                        visible: root.touched.length > 0
                        name: I18n.t("settings.resetPage")
                        base: Colors.inkRaised
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: visible ? caption.implicitWidth + Metrics.m * 2 : 0
                        height: Metrics.module
                        radius: Metrics.pill(height)
                        onClicked: Config.reset(root.touched)
                        Label { id: caption; anchors.centerIn: parent; text: again.name; strong: true }
                    }
                }
                Label { width: root.wide; leftPadding: Metrics.m; visible: Config.problem; text: Config.problem; wrapMode: Text.Wrap; color: Colors.danger }
                Label { width: root.wide; leftPadding: Metrics.m; visible: !!root.query && root.sections.length === 0; text: I18n.t("launcher.none"); color: Colors.muted }
                Repeater {
                    model: root.sections
                    Column {
                        id: section
                        required property var modelData
                        width: root.wide
                        spacing: Metrics.hair
                        Label { leftPadding: Metrics.m; topPadding: Metrics.xs; bottomPadding: Metrics.s; text: section.modelData.title; strong: true; color: Colors.muted }
                        Repeater {
                            model: section.modelData.items
                            SettingRow { required property var modelData; required property int index; width: root.wide; item: modelData; first: index === 0; last: index === section.modelData.items.length - 1 }
                        }
                    }
                }
                Loader {
                    active: !root.query && !!root.chosen.page
                    visible: active
                    width: root.wide
                    source: active ? `pages/${root.chosen.id[0].toUpperCase()}${root.chosen.id.slice(1)}Page.qml` : ""
                }
                // A page of its own is found by the words on it.
                Repeater {
                    model: root.query ? Logic.GROUPS.filter(g => g.page && I18n.has(`find.${g.id}`) && Logic.finds(root.query, I18n.t(`settings.${g.id}`), I18n.t(`find.${g.id}`))) : []
                    ListRow { required property var modelData; ground: Colors.inkRaised; radius: Metrics.radiusCard; implicitWidth: root.wide; icon: modelData.icon; name: I18n.t(`settings.${modelData.id}`); onClicked: { search.text = ""; Settings.group = Logic.GROUPS.indexOf(modelData); } }
                }
                Row {
                    visible: !root.query && root.chosen.id === "desktop"
                    spacing: Metrics.s
                    component Go: ListRow { ground: Colors.inkRaised; radius: Metrics.radiusCard; implicitWidth: (root.wide - Metrics.s * 2) / 3 }
                    Go { icon: "image"; name: I18n.t("settings.wallpaper"); onClicked: Panels.open("wallpaper") }
                    Go { icon: "layout"; name: I18n.t("editor.desktop"); onClicked: Editor.open("desktop") }
                    Go { icon: "lock"; name: I18n.t("editor.lock"); onClicked: Editor.open("lock") }
                }
            }
        }
    }
    // A line around it, so it stands off the black shapes behind it.
    Rectangle { objectName: "ring"; anchors.fill: parent; radius: Metrics.radiusWindow; color: "transparent"; border { width: 1; color: Colors.lift(Colors.inkRaised) } }
    Watched { name: "settings" }
}
