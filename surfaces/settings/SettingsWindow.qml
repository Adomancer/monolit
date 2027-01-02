import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.services
import qs.surfaces.panels
import qs.theme
import "../../logic/settings.mjs" as Logic

// Every option, in a normal window. It opens on a wall of stones, one for each page. Changes apply at once.
FloatingWindow {
    id: root
    readonly property var chosen: Logic.GROUPS[Settings.group] ?? null      // none on the wall
    readonly property string query: search.text.trim()
    readonly property bool home: !chosen && !query
    readonly property int edge: Metrics.edge
    readonly property int wide: width - edge * 2
    readonly property int half: (wide - Metrics.s) / 2
    // Pages that change how things look show it.
    readonly property bool shows: !query && ["look", "bar", "windows"].includes(chosen?.id)
    // What the page lists: the sections of a group, or everything that fits the search.
    readonly property var sections: query
        ? Logic.find(query, I18n.t).map(g => ({ title: I18n.t(`settings.${g.id}`), items: g.items }))
        : chosen ? chosen.sections.map(s => ({ title: I18n.t(`head.${s.id}`), items: s.items })) : []
    readonly property var laid: Logic.columns(sections, shows ? 4 : 0)
    readonly property var touched: query || !chosen ? [] : Logic.items(chosen).filter(i => Config.values && Config.changed(i.key)).map(i => i.key)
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
        id: keys
        anchors.fill: parent
        focus: true
        property int last: -1           // the page that was open, to go on from its stone
        function show(group: int): void { search.text = ""; if (Settings.group >= 0) last = Settings.group; Settings.group = group; forceActiveFocus(); }
        function goBack(): void {
            if (search.text) search.text = "";
            else if (root.chosen) { show(-1); if (front.item) front.item.focusOn(Logic.WALL.findIndex(s => s.id === Logic.GROUPS[last].id)); }
            else Settings.active = false;
        }
        // Ctrl with Page Up or Down goes through the pages.
        function turn(by: int): void { const n = Logic.GROUPS.length; show(Settings.group < 0 ? by > 0 ? 0 : n - 1 : (Settings.group + by + n) % n); }
        Keys.onEscapePressed: goBack()
        Keys.onPressed: event => {
            if (event.modifiers & Qt.ControlModifier && [Qt.Key_PageUp, Qt.Key_PageDown].includes(event.key)) turn(event.key === Qt.Key_PageDown ? 1 : -1);
            else if (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier) search.focusInput();
            else if (root.home && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) front.item.focusOn(0);
            else return;
            event.accepted = true;
        }
        Item {
            id: head
            x: root.edge
            y: root.edge
            width: root.wide
            height: Metrics.row
            Press {
                id: back
                visible: !root.home
                name: I18n.t("settings.back")
                width: height
                height: parent.height
                radius: Metrics.radiusCard
                base: Colors.inkRaised
                onClicked: keys.goBack()
                Icon { anchors.centerIn: parent; name: "caretLeft" }
            }
            Mark { id: logo; visible: root.home; x: Metrics.s; anchors.verticalCenter: parent.verticalCenter; height: Metrics.xl }
            Display {
                anchors { left: root.home ? logo.right : back.right; leftMargin: Metrics.m; right: again.visible ? again.left : search.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
                text: root.query || I18n.t(root.chosen ? `settings.${root.chosen.id}` : "action.settings")
                textFormat: Text.PlainText
                font.pixelSize: Fonts.heading
                elide: Text.ElideRight
            }
            Press {
                id: again
                visible: root.touched.length > 0
                name: I18n.t("settings.resetPage")
                base: Colors.inkRaised
                anchors { right: search.left; rightMargin: Metrics.s }
                width: caption.implicitWidth + Metrics.m * 2
                height: parent.height
                radius: Metrics.radiusCard
                onClicked: Config.reset(root.touched)
                Label { id: caption; anchors.centerIn: parent; text: again.name; strong: true }
            }
            Field { id: search; anchors.right: parent.right; implicitWidth: Metrics.module * 8; radius: Metrics.radiusCard; inside: true; icon: "search"; placeholder: I18n.t("settings.searchAll"); onCancelled: keys.goBack() }
        }
        Item {
            id: body
            x: root.edge
            y: head.y + head.height + Metrics.snug
            width: root.wide
            height: parent.height - y - root.edge - (root.home ? 0 : rail.height + Metrics.s)
            readonly property real spare: height - page.contentHeight
            // A short page fills up with its own name.
            Display {
                id: poster
                visible: !!root.chosen && !root.query && body.spare > contentHeight * .8
                x: Metrics.s
                y: parent.height - height * .9
                width: parent.width - Metrics.s * 2
                text: root.chosen ? I18n.t(`settings.${root.chosen.id}`) : ""
                verticalAlignment: Text.AlignBottom
                fontSizeMode: Text.HorizontalFit
                font.pixelSize: Metrics.px(240)
                color: Colors.inkRaised
                opacity: page.near
                Accessible.ignored: true
            }
            // A page comes a little closer as it opens.
            NumberAnimation { id: arrive; target: page; property: "near"; from: 0; to: 1; duration: Motion.page; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.easeOut }
            Connections { target: Settings; function onGroupChanged(): void { page.contentY = 0; arrive.restart(); } }
            Connections { target: root; function onQueryChanged(): void { page.contentY = 0; } }
            Page {
                id: page
                property real near: 1
                edge: 0
                opacity: near
                scale: .97 + near * .03
                Loader {
                    id: front
                    active: root.home
                    visible: active
                    width: root.wide
                    height: active ? Math.max(body.height, Metrics.module * 14) : 0
                    sourceComponent: Front { onOpened: id => keys.show(Logic.GROUPS.findIndex(g => g.id === id)) }
                }
                Label { width: root.wide; leftPadding: Metrics.m; visible: Config.problem; text: Config.problem; wrapMode: Text.Wrap; color: Colors.danger }
                Label { width: root.wide; leftPadding: Metrics.m; visible: !!root.query && root.sections.length === 0 && !found.count; text: I18n.t("launcher.none"); color: Colors.muted }

                component Section: Column {
                    id: section
                    required property var modelData
                    width: parent?.width ?? 0
                    spacing: Metrics.xs
                    Label { leftPadding: Metrics.m; topPadding: Metrics.xs; bottomPadding: Metrics.xs; text: section.modelData.title; strong: true; color: Colors.muted }
                    Repeater {
                        model: section.modelData.items
                        SettingCard { required property var modelData; width: section.width; item: modelData }
                    }
                }
                Repeater { model: root.laid.wide; Section {} }
                Row {
                    visible: !root.home && (root.sections.length > 0 || root.shows)
                    spacing: Metrics.s
                    Column {
                        width: root.half
                        spacing: Metrics.s
                        Loader {
                            active: root.shows
                            visible: active
                            width: parent.width
                            height: active ? Math.round(width * .5) : 0
                            sourceComponent: Preview { panel: root.chosen?.id !== "windows"; windows: root.chosen?.id === "windows" }
                        }
                        Repeater { model: root.laid.left; Section {} }
                    }
                    Column {
                        width: root.half
                        spacing: Metrics.s
                        Repeater { model: root.laid.right; Section {} }
                    }
                }
                Loader {
                    active: !root.query && !!root.chosen?.page
                    visible: active
                    width: root.wide
                    source: active ? `pages/${root.chosen.id[0].toUpperCase()}${root.chosen.id.slice(1)}Page.qml` : ""
                }
                // A page of its own is found by the words on it.
                Repeater {
                    id: found
                    model: root.query ? Logic.GROUPS.filter(g => g.page && I18n.has(`find.${g.id}`) && Logic.finds(root.query, I18n.t(`settings.${g.id}`), I18n.t(`find.${g.id}`))) : []
                    ListRow { required property var modelData; ground: Colors.inkRaised; radius: Metrics.radiusCard; implicitWidth: root.wide; icon: modelData.icon; name: I18n.t(`settings.${modelData.id}`); onClicked: keys.show(Logic.GROUPS.indexOf(modelData)) }
                }
                Row {
                    visible: !root.query && root.chosen?.id === "desktop"
                    spacing: Metrics.s
                    component Go: Press {
                        id: go
                        property string icon
                        base: Colors.inkRaised
                        radius: Metrics.radiusCard
                        width: (root.wide - Metrics.s * 2) / 3
                        height: Metrics.module * 4
                        Icon { x: Metrics.m; y: Metrics.m; name: go.icon }
                        Display { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: Metrics.m; rightMargin: Metrics.s; bottomMargin: Metrics.snug } text: go.name; font.pixelSize: Fonts.large; elide: Text.ElideRight }
                    }
                    Go { icon: "image"; name: I18n.t("settings.wallpaper"); onClicked: Panels.open("wallpaper") }
                    Go { icon: "layout"; name: I18n.t("editor.desktop"); onClicked: Editor.open("desktop") }
                    Go { icon: "lock"; name: I18n.t("editor.lock"); onClicked: Editor.open("lock") }
                }
            }
        }
        // Every page within one click, on each of them.
        Row {
            id: rail
            visible: !root.home
            x: root.edge
            y: parent.height - root.edge - height
            height: Metrics.xxl
            spacing: Metrics.xs
            Repeater {
                model: Logic.GROUPS
                Press {
                    id: jump
                    required property var modelData
                    required property int index
                    readonly property bool on: !root.query && Settings.group === index
                    name: I18n.t(`settings.${modelData.id}`)
                    width: (root.wide - Metrics.xs * (Logic.GROUPS.length - 1)) / Logic.GROUPS.length
                    height: rail.height
                    radius: Metrics.radiusCard
                    base: on ? Colors.accent : Colors.inkRaised
                    onClicked: keys.show(index)
                    Icon { anchors.centerIn: parent; name: jump.modelData.icon; color: jump.on ? Colors.accentInk : Colors.paper }
                    // A newer release is waiting.
                    Rectangle { visible: jump.modelData.id === "updates" && Updates.available; anchors { right: parent.right; top: parent.top; margins: Metrics.snug } width: Metrics.s; height: width; radius: Metrics.pill(height); color: jump.on ? Colors.accentInk : Colors.accent }
                }
            }
        }
    }
    // A line around it, so it stands off the black shapes behind it.
    Rectangle { objectName: "ring"; anchors.fill: parent; radius: Metrics.radiusWindow; color: "transparent"; border { width: 1; color: Colors.lift(Colors.inkRaised) } }
    Watched { name: "settings" }
}
