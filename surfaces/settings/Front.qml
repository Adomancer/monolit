import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../logic/settings.mjs" as Logic
import "../../logic/barlayout.mjs" as Layout
import "../../logic/usage.mjs" as Times

// The first page: a wall with one stone for every group. Each shows how things are now and opens its page.
FocusScope {
    id: root
    signal opened(id: string)
    readonly property int gap: Metrics.s
    readonly property var bar: Layout.parse(Config.values["bar.layout"])
    readonly property var monitor: Displays.monitors[0]?.now ?? null
    property real used: 0
    Component.onCompleted: { Usage.mark(); used = Times.day(Usage.data, Usage.today()).total; if (!Displays.monitors.length) Displays.read(); }
    function focusOn(index: int): void { stones.itemAt(Math.max(0, index))?.forceActiveFocus(Qt.TabFocusReason); }

    // What is large on a stone.
    readonly property var says: ({
        notifications: I18n.t(Notifs.silent ? "set.notifications.dnd" : "osd.on"),
        sound: Audio.muted ? I18n.t("osd.off") : `${Audio.percent}%`,
        idle: say("idle.lock"),
        wellbeing: Config.values["wellbeing.track"] ? Usage.span(used) : I18n.t("osd.off"),
        displays: monitor ? `${monitor.w}×${monitor.h}` : "",
        windows: say("windows.gapsIn"),
        other: I18n.t(`choice.${Config.values["language"]}`),
        updates: Updates.available ? I18n.t("updates.install") : (/^v\d+\.\d+\.\d+/.exec(Updates.version) ?? [""])[0],
    })
    function say(key: string): string {
        const item = Logic.items(Logic.GROUPS.find(g => Logic.items(g).some(i => i.key === key))).find(i => i.key === key), words = Logic.shown(item, Config.values[key]);
        return I18n.t(words[0], words[1]);
    }

    Repeater {
        id: stones
        model: Logic.WALL
        Press {
            id: stone
            required property var modelData
            required property int index
            readonly property string group: modelData.id
            readonly property bool pale: group === "idle"
            readonly property bool loud: group === "updates" && Updates.available
            readonly property color writing: loud ? Colors.accentInk : pale ? Colors.ink : Colors.paper
            // Whole pixels, and the last stone of a row ends at the edge.
            function across(n: int): int { return Math.round(n * (root.width + root.gap) / 12); }
            function down(n: int): int { return Math.round(n * (root.height + root.gap) / 12); }
            x: across(modelData.x)
            y: down(modelData.y)
            width: across(modelData.x + modelData.w) - x - root.gap
            height: down(modelData.y + modelData.h) - y - root.gap
            radius: Metrics.radiusCard
            base: loud ? Colors.accent : pale ? Colors.paper : Colors.inkRaised
            name: I18n.t(`settings.${group}`)
            onClicked: root.opened(group)
            Keys.onPressed: event => {
                const way = ({ [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] })[event.key];
                if (!way || event.modifiers & Qt.ControlModifier) return;
                root.focusOn(Logic.neighbour(index, way[0], way[1]));
                event.accepted = true;
            }
            Loader { anchors.fill: parent; sourceComponent: stone.group === "look" ? look : stone.group === "desktop" ? desktop : stone.group === "bar" ? bar : plain }

            // A name on a picture stands on a stone of its own.
            component Plate: Rectangle {
                property string more
                anchors { left: parent.left; bottom: parent.bottom; margins: Metrics.s }
                width: words.width + Metrics.m * 2
                height: words.height + Metrics.s * 2
                radius: Metrics.radiusControl
                color: stone.hovered ? Colors.lift(Colors.ink) : Colors.ink
                Column {
                    id: words
                    anchors.centerIn: parent
                    Display { text: stone.name; font.pixelSize: Fonts.heading }
                    Label { visible: parent.parent.more; text: parent.parent.more; color: Colors.muted }
                }
            }
            Component {
                id: look
                Preview { Plate { more: `${I18n.t(`choice.${Config.values["style"]}`)} · ${I18n.t(Colors.light ? "choice.light" : "choice.dark")}` } }
            }
            Component {
                id: desktop
                // Some of the wallpapers, and the one of now.
                ClippingRectangle {
                    id: wall
                    color: Colors.inkRaised
                    radius: stone.radius
                    readonly property var others: {
                        const all = Tones.order, at = Math.max(0, all.indexOf(Wallpapers.saved)), list = [];
                        for (let i = 1; i < all.length && list.length < 3; i++) list.push(all[(at + i * Math.max(1, Math.floor(all.length / 4))) % all.length]);
                        return list.filter((p, i) => p !== Wallpapers.saved && list.indexOf(p) === i);
                    }
                    component Picture: Image { fillMode: Image.PreserveAspectCrop; asynchronous: true; clip: true }
                    readonly property int strip: others.length ? Math.round(height * .3) : 0
                    Row {
                        spacing: Metrics.xs
                        Repeater {
                            model: wall.others
                            Picture { required property string modelData; required property int index; width: (wall.width - Metrics.xs * (wall.others.length - 1)) / wall.others.length; height: wall.strip; source: Paths.url(modelData); sourceSize: Qt.size(0, 200) }
                        }
                    }
                    Picture { y: wall.strip ? wall.strip + Metrics.xs : 0; width: parent.width; height: parent.height - y; source: Paths.url(Wallpapers.shown); sourceSize: Qt.size(0, 480) }
                    Plate {}
                }
            }
            Component {
                id: bar
                Item {
                    Display { id: title; anchors { left: parent.left; leftMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: stone.name; font.pixelSize: Fonts.heading }
                    Rectangle {
                        anchors { left: title.right; leftMargin: Metrics.l; right: parent.right; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
                        height: Metrics.module
                        radius: Metrics.pill(height)
                        color: Colors.ink
                        opacity: Config.values["bar.visible"] ? 1 : .5
                        component Parts: Label { property var of; anchors.verticalCenter: parent.verticalCenter; text: of.map(p => I18n.t(`part.${p}`)).join("  "); font.pixelSize: Fonts.small; strong: true }
                        Parts { of: root.bar.left; anchors { left: parent.left; leftMargin: Metrics.m } }
                        Parts { of: root.bar.centre; anchors.horizontalCenter: parent.horizontalCenter; color: Colors.muted }
                        Parts { of: root.bar.right; anchors { right: parent.right; rightMargin: Metrics.m } }
                    }
                }
            }
            Component {
                id: plain
                Item {
                    Icon { id: glyph; x: Metrics.m; y: Metrics.m; name: Logic.GROUPS.find(g => g.id === stone.group).icon; color: stone.writing }
                    Display { anchors { left: glyph.right; leftMargin: Metrics.s; right: parent.right; rightMargin: Metrics.m; verticalCenter: glyph.verticalCenter } horizontalAlignment: Text.AlignRight; text: root.says[stone.group] ?? ""; elide: Text.ElideRight; color: stone.writing; font.pixelSize: stone.modelData.w > 2 ? Fonts.large : Fonts.title }
                    Track { visible: stone.group === "sound"; anchors { left: parent.left; right: parent.right; top: glyph.bottom; margins: Metrics.m } height: stone.height < Metrics.module * 3.5 ? Metrics.snug : Metrics.px(24); radius: Metrics.pill(height); color: Colors.ink; fill: Audio.percent / 100; fillColor: Audio.muted ? Colors.muted : Colors.paper }
                    Display { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: Metrics.m; rightMargin: Metrics.s; bottomMargin: Metrics.snug } text: stone.name; elide: Text.ElideRight; color: stone.writing; font.pixelSize: stone.modelData.w > 2 ? Fonts.large : Metrics.px(28) }
                }
            }
        }
    }
}
