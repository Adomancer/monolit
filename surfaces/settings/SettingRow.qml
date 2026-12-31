import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/settings.mjs" as Logic
import "../../logic/config.mjs" as Schema

// One option: its name on the left, its control on the right.
Rectangle {
    id: root
    required property var item
    readonly property var value: Config.values[item.key]
    readonly property var rule: Schema.SCHEMA[item.key]
    readonly property int control: Metrics.module * 8
    height: Metrics.row
    color: Colors.inkRaised

    Label { anchors { left: parent.left; leftMargin: Metrics.l; right: box.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: I18n.t(`set.${root.item.key}`); elide: Text.ElideRight }
    Loader { id: box; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: root.control; sourceComponent: ({ toggle: toggle, choice: choice, number: number, text: text })[root.item.kind] }

    Component {
        id: toggle
        ListRow { implicitWidth: root.control; name: I18n.t(root.value ? "osd.on" : "osd.off"); on: root.value; Accessible.name: I18n.t(`set.${root.item.key}`); onClicked: Config.set(root.item.key, !root.value) }
    }
    Component {
        id: choice
        Row {
            spacing: Metrics.gap
            Repeater {
                model: root.item.of
                ListRow { required property string modelData; implicitWidth: (root.control - Metrics.gap * (root.item.of.length - 1)) / root.item.of.length; name: I18n.t(`choice.${modelData}`); on: root.value === modelData; onClicked: Config.set(root.item.key, modelData) }
            }
        }
    }
    Component {
        id: number
        Item {
            LevelRow {
                anchors.fill: parent
                name: ""
                value: root.value === 0 && root.item.key.startsWith("idle.") ? I18n.t("osd.off") : I18n.t(root.item.unit ? `unit.${root.item.unit}` : "unit.none", root.item.unit === "ms" ? root.value / 1000 : root.item.unit === "seconds" ? root.value / 60 : root.value)
                fill: (root.value - root.rule.min) / (Math.min(root.rule.max, root.item.key.startsWith("idle.") ? 3600 : root.rule.max) - root.rule.min)
                onStepped: d => Config.set(root.item.key, Logic.stepped(root.value, d, root.item.step, root.rule.min, root.rule.max))
                onMoved: f => {
                    const top = root.item.key.startsWith("idle.") ? 3600 : root.rule.max;
                    const v = Math.round((root.rule.min + f * (top - root.rule.min)) / root.item.step) * root.item.step;
                    Config.set(root.item.key, Math.max(root.rule.min, Math.min(top, v)));
                }
            }
        }
    }
    Component {
        id: text
        Field {
            id: field
            implicitWidth: root.control
            property bool refused: false
            color: refused ? Colors.danger : Colors.paper
            text: root.value
            placeholder: root.item.key === "accent" ? "auto" : ""
            function store(v: string): void { refused = v !== root.value && !Config.set(root.item.key, v); }
            onAccepted: v => store(v.trim())
            onBlurred: store(text.trim())
            onCancelled: { refused = false; text = root.value; }
        }
    }
}
