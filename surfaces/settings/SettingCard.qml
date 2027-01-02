import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/settings.mjs" as Logic
import "../../logic/config.mjs" as Schema

// One option on a stone of its own: its name, a word about it where that helps, and under that its control.
// A switch stands beside the name. A button to undo appears once the value differs from the default.
Stone {
    id: root
    required property var item
    readonly property var value: Config.values[item.key]
    readonly property string title: I18n.t(`set.${item.key}`)
    readonly property string hint: I18n.has(`hint.${item.key}`) ? I18n.t(`hint.${item.key}`) : ""
    readonly property int rim: ["number", "palette", "toggle"].includes(item.kind) ? Metrics.m : Metrics.s     // a control with corners lies closer, so that they share a centre with the card
    readonly property int control: width - rim * 2
    readonly property bool beside: item.kind === "toggle"
    readonly property bool changed: value !== Schema.SCHEMA[item.key].value
    property string says                // what a number is now
    function set(v: var): bool { return Config.set(item.key, v); }
    height: beside ? Math.max(Metrics.rowTall, words.height + Metrics.snug * 2) : box.y + box.implicitHeight + rim
    radius: Metrics.radiusCard
    color: Colors.inkRaised

    Column {
        id: words
        anchors { left: parent.left; leftMargin: Metrics.m; right: undo.visible ? undo.left : root.beside ? box.left : number.left; rightMargin: Metrics.s }
        y: root.beside ? Math.round((root.height - height) / 2) : Metrics.snug
        Label { width: parent.width; text: root.title; strong: true; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        Label { width: parent.width; visible: root.hint; text: root.hint; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; color: Colors.muted; font.pixelSize: Fonts.small }
    }
    Display { id: number; anchors { right: parent.right; rightMargin: Metrics.m; verticalCenter: words.verticalCenter } text: root.says; font.pixelSize: Fonts.large }
    Press {
        id: undo
        visible: root.changed
        anchors { right: root.beside ? box.left : number.left; rightMargin: root.beside || root.says ? Metrics.s : 0; verticalCenter: words.verticalCenter }
        width: Metrics.xl
        height: Metrics.xl
        radius: Metrics.pill(height)
        base: "transparent"
        name: I18n.t("settings.reset")
        onClicked: Config.reset([root.item.key])
        Icon { anchors.centerIn: parent; name: "undo"; color: undo.hovered ? Colors.paper : Colors.muted; font.pixelSize: Fonts.title }
    }
    Loader {
        id: box
        x: root.width - width - root.rim
        y: root.beside ? Math.round((root.height - height) / 2) : words.y + words.height + Metrics.snug
        width: root.beside ? implicitWidth : root.control
        height: implicitHeight
        sourceComponent: ({ toggle: toggle, choice: choice, number: number_, text: text, place: place, palette: palette, accent: accent, bar: bar, clock: clock, style: style })[root.item.kind]
    }

    // One track with a segment for each answer.
    component Choices: Rectangle {
        id: track
        property var of
        property var nameOf: v => I18n.t(`choice.${v}`)
        implicitHeight: Metrics.module
        radius: Metrics.radiusControl
        color: Colors.ink
        Row {
            anchors { fill: parent; margins: Metrics.xs }
            Repeater {
                model: track.of
                Press {
                    id: one
                    required property string modelData
                    readonly property bool on: root.value === modelData
                    name: track.nameOf(modelData)
                    width: parent.width / track.of.length
                    height: parent.height
                    radius: Metrics.inside(track.radius, Metrics.xs)
                    base: on ? Colors.accent : "transparent"
                    onClicked: root.set(modelData)
                    Label { anchors.centerIn: parent; width: Math.min(implicitWidth, one.width - Metrics.s); text: one.name; elide: Text.ElideRight; strong: one.on; color: one.on ? Colors.accentInk : Colors.paper }
                }
            }
        }
    }
    component Entry: Field {
        id: field
        property string shown: root.value
        property bool refused: false
        radius: Metrics.radiusControl
        implicitWidth: root.control
        implicitHeight: Metrics.module
        inside: true
        color: refused ? Colors.danger : Colors.ink
        text: shown
        function store(typed: string): void {
            const v = typed === "" && root.item.key === "accent" ? "auto" : typed;
            if (v === root.value) return;
            const font = root.item.key.endsWith("Font") && v !== "" && !Fonts.installed(v);
            refused = font || !root.set(v);
        }
        onShownChanged: { text = shown; refused = false; }
        onAccepted: v => store(v.trim())
        onBlurred: store(text.trim())
        onCancelled: { refused = false; text = shown; }
    }

    Component { id: toggle; Switch { name: root.title; on: root.value; onClicked: root.set(!root.value) } }
    Component { id: choice; Choices { of: root.item.of } }
    Component { id: clock; Choices { of: Logic.CLOCKS; nameOf: f => I18n.time(new Date(2027, 0, 1, 15, 7, 42), f) } }
    Component { id: text; Entry { placeholder: root.item.key.endsWith("Font") ? "Sofia Sans" : "" } }
    Component { id: bar; BarEditor { value: root.value; onArranged: l => root.set(l) } }
    Component { id: place; PlacePicker { implicitHeight: Metrics.module * 4; value: root.value; nameOf: p => I18n.t(`place.${p}`); onPicked: p => root.set(p) } }
    // The three styles as small pictures.
    Component {
        id: style
        Row {
            spacing: Metrics.s
            Repeater {
                model: root.item.key ? Schema.SCHEMA[root.item.key].of : []
                Press {
                    id: kind
                    required property string modelData
                    readonly property bool on: root.value === modelData
                    name: I18n.t(`choice.${modelData}`)
                    width: (root.control - Metrics.s * 2) / 3
                    height: picture.height + word.height + Metrics.s * 2 + Metrics.xs
                    radius: Metrics.radiusControl
                    base: on ? Colors.accent : Colors.ink
                    onClicked: root.set(modelData)
                    Preview { id: picture; x: Metrics.xs; y: Metrics.xs; width: parent.width - Metrics.xs * 2; height: width * .56; radius: Metrics.inside(kind.radius, Metrics.xs); bare: true; style: kind.modelData }
                    Display { id: word; anchors { horizontalCenter: parent.horizontalCenter; top: picture.bottom; topMargin: Metrics.s } text: kind.name; color: kind.on ? Colors.accentInk : Colors.paper }
                }
            }
        }
    }
    Component {
        id: number_
        Track {
            id: track
            // Something that changes the size of this window waits until the pointer lets go.
            property var pending: null
            readonly property real now: pending ?? root.value
            readonly property var words: Logic.shown(root.item, now)
            implicitHeight: Metrics.px(24)
            radius: Metrics.pill(height)        // the same in every style
            color: Colors.ink
            fill: (now - root.item.min) / (root.item.max - root.item.min)
            Binding { target: root; property: "says"; value: I18n.t(track.words[0], track.words[1]) }
            LevelInput {
                id: input
                anchors { fill: parent; topMargin: -Metrics.s; bottomMargin: -Metrics.s }
                inset: track.least / 2
                scrolls: false
                onStepped: d => root.set(Logic.stepped(root.value, d, root.item.step, root.item.min, root.item.max))
                onMoved: f => { const v = Logic.at(root.item, f); if (root.item.late) track.pending = v; else if (v !== root.value) root.set(v); }
                onReleased: if (track.pending !== null) { root.set(track.pending); track.pending = null; }
            }
            FocusRing { visible: input.ringed; anchors.margins: -Metrics.ring * 2; radius: track.radius + Metrics.ring * 2; border.color: Colors.paper }
        }
    }
    Component {
        id: palette
        Row {
            spacing: Metrics.snug
            Repeater {
                model: Schema.SCHEMA[root.item.key].of
                Swatch { required property string modelData; name: I18n.t(`palette.${modelData}`); fill: Colors.groundOf(modelData); on: root.value === modelData; icon: on ? "check" : modelData === "wallpaper" ? "image" : ""; onClicked: root.set(modelData) }
            }
        }
    }
    Component {
        id: accent
        Column {
            spacing: Metrics.snug
            Row {
                leftPadding: Metrics.s
                spacing: Metrics.snug
                Swatch { name: I18n.t("palette.wallpaper"); fill: Colors.ink; on: root.value === "auto"; icon: on ? "check" : "image"; onClicked: root.set("auto") }
                Repeater {
                    model: Colors.accents
                    Swatch { required property color modelData; name: `${modelData}`; fill: modelData; on: root.value.toLowerCase() === name; onClicked: root.set(name) }
                }
            }
            Entry { shown: root.value === "auto" ? "" : root.value; placeholder: I18n.t("settings.hex") }
        }
    }
}
