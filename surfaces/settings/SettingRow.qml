import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/settings.mjs" as Logic
import "../../logic/config.mjs" as Schema

// One option: its name, and a word about it where that helps, on the left; its control on the right.
// Rows of a section join into one card. A button to undo appears once the value differs from the default.
Stone {
    id: root
    required property var item
    property bool first: true
    property bool last: true
    readonly property var value: Config.values[item.key]
    readonly property string title: I18n.t(`set.${item.key}`)
    readonly property string hint: I18n.has(`hint.${item.key}`) ? I18n.t(`hint.${item.key}`) : ""
    readonly property int control: Metrics.module * 8
    readonly property bool whole: item.kind === "bar"      // the control takes the full width, under the name
    readonly property bool changed: value !== Schema.SCHEMA[item.key].value
    readonly property int head: hint ? Metrics.rowTall : Metrics.row
    function set(v: var): bool { return Config.set(item.key, v); }
    height: whole ? head + box.implicitHeight + Metrics.s : Math.max(head, box.implicitHeight + Metrics.s * 2)
    radius: Metrics.radiusJoint
    topLeftRadius: first ? Metrics.radiusCard : radius
    topRightRadius: topLeftRadius
    bottomLeftRadius: last ? Metrics.radiusCard : radius
    bottomRightRadius: bottomLeftRadius
    color: Colors.inkRaised

    Column {
        id: words
        anchors { left: parent.left; leftMargin: Metrics.m; right: undo.left; rightMargin: Metrics.s }
        y: Math.round(((root.whole ? root.head : root.height) - height) / 2)
        Label { width: parent.width; text: root.title; wrapMode: Text.Wrap; maximumLineCount: root.hint ? 1 : 2; elide: Text.ElideRight }
        Label { width: parent.width; visible: root.hint; text: root.hint; elide: Text.ElideRight; color: Colors.muted; font.pixelSize: Fonts.small }
    }
    Press {
        id: undo
        visible: root.changed
        anchors { right: root.whole ? parent.right : box.left; rightMargin: Metrics.s; verticalCenter: words.verticalCenter }
        width: Metrics.module
        height: Metrics.module
        radius: Metrics.pill(height)
        base: "transparent"
        name: I18n.t("settings.reset")
        onClicked: Config.reset([root.item.key])
        Icon { anchors.centerIn: parent; name: "undo"; color: undo.hovered ? Colors.paper : Colors.muted; font.pixelSize: Fonts.title }
    }
    Loader {
        id: box
        anchors { right: parent.right; rightMargin: Metrics.s; bottom: root.whole ? parent.bottom : undefined; bottomMargin: Metrics.s; verticalCenter: root.whole ? undefined : parent.verticalCenter }
        width: root.whole ? parent.width - Metrics.s * 2 : root.control
        height: implicitHeight
        sourceComponent: ({ toggle: toggle, choice: choice, number: number, text: text, place: place, palette: palette, accent: accent, bar: bar, clock: clock })[root.item.kind]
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
                    Label { anchors.centerIn: parent; width: Math.min(implicitWidth, one.width - Metrics.s); text: one.name; elide: Text.ElideRight; strong: one.on; color: one.on ? Colors.onAccent : Colors.paper }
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

    Component { id: toggle; Item { implicitHeight: Metrics.module; Switch { anchors { right: parent.right; verticalCenter: parent.verticalCenter } name: root.title; on: root.value; onClicked: root.set(!root.value) } } }
    Component { id: choice; Choices { of: root.item.of } }
    Component { id: clock; Choices { of: Logic.CLOCKS; nameOf: f => I18n.time(new Date(2027, 0, 1, 15, 7, 42), f) } }
    Component { id: text; Entry { placeholder: root.item.key.endsWith("Font") ? "Sofia Sans" : "" } }
    Component { id: bar; BarEditor { value: root.value; onArranged: l => root.set(l) } }
    Component { id: place; Item { implicitHeight: Metrics.module * 3; PlacePicker { anchors.right: parent.right; width: Metrics.module * 5; height: parent.height; value: root.value; nameOf: p => I18n.t(`place.${p}`); onPicked: p => root.set(p) } } }
    Component {
        id: number
        LevelRow {
            // Something that changes the size of this window waits until the pointer lets go.
            property var pending: null
            readonly property real now: pending ?? root.value
            readonly property var says: Logic.shown(root.item, now)
            implicitHeight: Metrics.module
            radius: Metrics.radiusControl
            color: "transparent"
            track: Colors.ink
            value: I18n.t(says[0], says[1])
            fill: (now - root.item.min) / (root.item.max - root.item.min)
            onStepped: d => root.set(Logic.stepped(root.value, d, root.item.step, root.item.min, root.item.max))
            onMoved: f => { const v = Logic.at(root.item, f); if (root.item.late) pending = v; else if (v !== root.value) root.set(v); }
            onReleased: if (pending !== null) { root.set(pending); pending = null; }
        }
    }
    Component {
        id: palette
        Item {
            implicitHeight: Metrics.module
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: Metrics.s
                Repeater {
                    model: Schema.SCHEMA[root.item.key].of
                    Swatch { required property string modelData; name: I18n.t(`palette.${modelData}`); fill: Colors.palettes[modelData][0]; on: root.value === modelData; icon: on ? "check" : modelData === "wallpaper" ? "image" : ""; onClicked: root.set(modelData) }
                }
            }
        }
    }
    Component {
        id: accent
        Column {
            spacing: Metrics.s
            Item {
                width: root.control
                height: Metrics.module
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: Metrics.s
                    Swatch { name: I18n.t("palette.wallpaper"); fill: Colors.ink; on: root.value === "auto"; icon: on ? "check" : "image"; onClicked: root.set("auto") }
                    Repeater {
                        model: Colors.accents
                        Swatch { required property color modelData; name: `${modelData}`; fill: modelData; on: root.value.toLowerCase() === name; onClicked: root.set(name) }
                    }
                }
            }
            Entry { shown: root.value === "auto" ? "" : root.value; placeholder: I18n.t("settings.hex") }
        }
    }
}
