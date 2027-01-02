import QtQuick
import qs.components
import qs.services
import qs.surfaces.panels
import qs.theme
import "../../logic/layout.mjs" as Logic

Item {
    id: root
    signal done
    readonly property var current: Editor.current
    readonly property var icons: ({ clock: "clock", date: "calendar", lyrics: "microphone", music: "music", visualizer: "waveform", weather: "cloudSun", calendar: "calendar", battery: "batteryFull", system: "cpu", note: "note", picture: "image" })
    property int corner
    readonly property int half: Math.floor((width - Metrics.s) / 2)
    readonly property int third: Math.floor((width - Metrics.s * 2) / 3)

    // One kind of button everywhere: the icon beside the word, or above it when it is `tall`.
    component Choice: Press {
        id: choice
        property string icon
        property bool on: false
        property bool tall: false
        base: on ? Colors.accent : Colors.inkRaised
        width: tall ? root.third : root.half
        height: tall ? Metrics.rowTall : Metrics.module + Metrics.s
        radius: Math.min(root.corner, height / 2)
        opacity: enabled ? 1 : .5
        Grid {
            anchors.centerIn: parent
            columns: choice.tall ? 1 : 2
            spacing: choice.tall ? Metrics.xs : Metrics.s
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter
            Icon { visible: choice.icon; name: choice.icon; color: choice.on ? Colors.accentInk : Colors.paper }
            Label { width: Math.min(implicitWidth, choice.width - Metrics.s * 2 - (choice.icon && !choice.tall ? Metrics.l + Metrics.s : 0)); elide: Text.ElideRight; text: choice.name; strong: choice.on; color: choice.on ? Colors.accentInk : Colors.paper; font.pixelSize: choice.tall ? Fonts.small : Fonts.body }
        }
    }
    component Part: Column {
        id: part
        property string title
        default property alias content: flow.data
        width: root.width
        spacing: Metrics.s
        Label { leftPadding: Metrics.m; topPadding: Metrics.s; visible: part.title; text: part.title; strong: true; color: Colors.muted }
        Flow { id: flow; width: parent.width; spacing: Metrics.s }
    }

    Page {
        anchors.fill: undefined
        edge: 0
        width: parent.width
        height: parent.height - actions.height - Metrics.edge
        Part {
            Choice { name: I18n.t("editor.desktop"); icon: "layout"; on: Editor.place === "desktop"; onClicked: { Editor.show("desktop"); root.done(); } }
            Choice { name: I18n.t("editor.lock"); icon: "lock"; on: Editor.place === "lock"; onClicked: { Editor.show("lock"); root.done(); } }
        }
        Part {
            visible: !!root.current && root.current.type !== "password"
            title: root.current ? I18n.t(`widget.${root.current.type}`) : ""
            Repeater {
                model: root.current && Logic.TYPES[root.current.type].styles.length > 1 ? Logic.TYPES[root.current.type].styles : []
                Choice { required property string modelData; width: Logic.TYPES[root.current?.type]?.styles.length >= 3 ? root.third : root.half; name: I18n.t(`style.${modelData}`); on: root.current?.style === modelData; onClicked: { Editor.restyle(modelData); root.done(); } }
            }
            Loader {
                active: root.current?.type === "note" || root.current?.type === "picture"
                visible: active
                sourceComponent: Field {
                    readonly property string option: root.current?.type === "note" ? "text" : "path"
                    implicitWidth: root.width
                    implicitHeight: Metrics.module + Metrics.s
                    radius: Math.min(root.corner, height / 2)
                    placeholder: I18n.t(option === "text" ? "editor.noteText" : "editor.picturePath")
                    text: root.current?.options[option] ?? ""
                    onAccepted: value => { Editor.setOption(option, value); root.done(); }
                    onCancelled: root.done()
                }
            }
            Choice { name: I18n.t("editor.duplicate"); icon: "copy"; onClicked: { Editor.duplicate(); root.done(); } }
            Choice { name: I18n.t("editor.remove"); icon: "trash"; onClicked: { Editor.remove(); root.done(); } }
        }
        Part {
            title: I18n.t("editor.add")
            Repeater {
                model: Object.keys(root.icons)
                Choice { required property string modelData; tall: true; name: I18n.t(`widget.${modelData}`); icon: root.icons[modelData]; onClicked: { Editor.add(modelData); root.done(); } }
            }
        }
        Part {
            title: I18n.t("editor.layouts")
            Repeater {
                model: Logic.PRESETS
                Choice { required property string modelData; name: I18n.t(`preset.${modelData}`); onClicked: { Editor.preset(modelData); root.done(); } }
            }
            Choice { width: root.width; name: I18n.t(Editor.place === "lock" ? "editor.copyDesktop" : "editor.copyLock"); icon: "copy"; onClicked: { Editor.copyOther(); root.done(); } }
        }
    }
    Flow {
        id: actions
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: Metrics.s
        Choice { name: I18n.t("editor.undo"); icon: "undo"; enabled: Editor.history.past.length > 0; onClicked: { Editor.undo(); root.done(); } }
        Choice { name: I18n.t("editor.redo"); icon: "redo"; enabled: Editor.history.next.length > 0; onClicked: { Editor.redo(); root.done(); } }
        Choice { name: I18n.t("editor.cancel"); icon: "close"; onClicked: Editor.cancel() }
        Choice { name: I18n.t("editor.save"); icon: "check"; on: true; onClicked: Editor.save() }
    }
}
