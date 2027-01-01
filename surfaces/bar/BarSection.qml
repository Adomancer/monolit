import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// One of the three places in the bar, filled with the parts the config names.
BarGroup {
    id: root
    required property ShellScreen screen
    required property var parts
    property bool ends: false            // the right end, whose parts line up with the panel below
    property bool focusedHere: false
    property int room: 0                 // for the title and its neighbours
    readonly property int filled: slots.count ? list.filter(s => s?.shown).length : 0
    property var list: []
    readonly property int others: list.reduce((sum, s) => sum + (s?.shown && s.modelData !== "title" ? s.width : 0), 0)
    visible: filled > 0
    spacing: Metrics.pick(ends ? Metrics.gap : Metrics.s, 0, Metrics.gap)
    ground: Metrics.pick("transparent", Colors.ground, "transparent")

    readonly property var types: ({ launcher: launcher, workspaces: workspaces, title: title, tray: tray, volume: volume, status: status, clock: clock, power: power, recording: recording })
    component Plate: BarGroup { ground: Metrics.loose ? Colors.ground : "transparent" }
    component One: Plate { id: one; property string icon; property string opens; BarButton { id: button; name: one.opens; opens: one.opens; Icon { anchors.verticalCenter: parent.verticalCenter; name: one.icon; color: button.ink } } }
    Component { id: launcher; Plate { readonly property bool present: Config.values["bar.logo"]; BarButton { id: start; name: "launcher"; opens: "launcher"; Mark { anchors.verticalCenter: parent.verticalCenter; height: Fonts.bar; color: start.ink; stone: start.on ? start.ink : Colors.accent } } } }
    Component { id: power; One { icon: "power"; opens: "power" } }
    Component { id: workspaces; Plate { WorkspaceRow { screen: root.screen } } }
    Component { id: title; Plate {
        readonly property bool present: now.title !== "" && now.largest >= Metrics.module * 4   // less would only show dots
        NowBlock { id: now; focusedHere: root.focusedHere; largest: Math.min(root.room - root.others, Metrics.panel + Metrics.block) - Metrics.barPad * 2 }
    } }
    Component { id: tray; Tray {} }
    Component { id: status; Status { column: root.ends } }
    Component { id: clock; Clock { column: root.ends } }
    Component { id: recording; Recording {} }
    Component {
        id: volume
        Plate {
            BarButton {
                id: level
                name: `volume ${Audio.percent}`
                opens: "audio"
                onScrolled: delta => Audio.nudge(delta)
                onMenuRequested: Audio.toggleMute()
                Icon { anchors.verticalCenter: parent.verticalCenter; name: Audio.icon; color: level.ink }
                Display { anchors.verticalCenter: parent.verticalCenter; text: Audio.percent; font.pixelSize: Fonts.bar; color: Audio.muted ? Colors.muted : level.ink }
            }
        }
    }
    Repeater {
        id: slots
        model: root.parts
        Loader {
            required property string modelData
            // Not `visible` of the part itself: that is false too while the bar is hidden.
            readonly property bool shown: item?.present ?? true
            visible: shown
            sourceComponent: root.types[modelData] ?? null
        }
        onItemAdded: root.list = Array.from({ length: count }, (_, i) => itemAt(i))
        onItemRemoved: root.list = Array.from({ length: count }, (_, i) => itemAt(i))
    }
}
