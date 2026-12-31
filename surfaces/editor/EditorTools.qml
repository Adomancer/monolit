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
    readonly property real half: Metrics.half

    component Choice: ListRow { ground: Colors.block; implicitWidth: root.half }

    Page {
        anchors.fill: undefined
        width: parent.width
        height: parent.height - actions.height - Metrics.gap
        Row {
            spacing: Metrics.gap
            Choice { name: I18n.t("editor.desktop"); on: Editor.place === "desktop"; onClicked: { Editor.show("desktop"); root.done(); } }
            Choice { name: I18n.t("editor.lock"); on: Editor.place === "lock"; onClicked: { Editor.show("lock"); root.done(); } }
        }
        Group { visible: !!root.current; Heading { text: root.current ? I18n.t(`widget.${root.current.type}`) : "" } }
        Flow {
            visible: !!root.current && Logic.TYPES[root.current.type].styles.length > 1
            width: Metrics.column
            spacing: Metrics.gap
            Repeater {
                model: root.current ? Logic.TYPES[root.current.type].styles : []
                Choice { required property string modelData; name: I18n.t(`style.${modelData}`); on: root.current?.style === modelData; onClicked: { Editor.restyle(modelData); root.done(); } }
            }
        }
        Loader {
            active: root.current?.type === "note" || root.current?.type === "picture"
            visible: active
            sourceComponent: Field {
                readonly property string option: root.current?.type === "note" ? "text" : "path"
                placeholder: I18n.t(option === "text" ? "editor.noteText" : "editor.picturePath")
                text: root.current?.options[option] ?? ""
                onAccepted: value => { Editor.setOption(option, value); root.done(); }
                onCancelled: root.done()
            }
        }
        Row {
            visible: !!root.current && root.current.type !== "password"
            spacing: Metrics.gap
            Choice { name: I18n.t("editor.duplicate"); icon: "copy"; onClicked: { Editor.duplicate(); root.done(); } }
            Choice { name: I18n.t("editor.remove"); icon: "trash"; onClicked: { Editor.remove(); root.done(); } }
        }
        Group { Heading { text: I18n.t("editor.add") } }
        Grid {
            columns: 3
            spacing: Metrics.gap
            Repeater {
                model: Object.keys(root.icons)
                Tile { required property string modelData; name: I18n.t(`widget.${modelData}`); icon: root.icons[modelData]; onClicked: { Editor.add(modelData); root.done(); } }
            }
        }
        Group { Heading { text: I18n.t("editor.layouts") } }
        Flow {
            width: Metrics.column
            spacing: Metrics.gap
            Repeater {
                model: Logic.PRESETS
                Choice { required property string modelData; name: I18n.t(`preset.${modelData}`); onClicked: { Editor.preset(modelData); root.done(); } }
            }
            ListRow { implicitWidth: Metrics.column; ground: Colors.block; name: I18n.t(Editor.place === "lock" ? "editor.copyDesktop" : "editor.copyLock"); icon: "copy"; onClicked: { Editor.copyOther(); root.done(); } }
        }
    }
    Column {
        id: actions
        anchors.bottom: parent.bottom
        spacing: Metrics.gap
        bottomPadding: Metrics.loose ? Metrics.gap : 0
        Row {
            spacing: Metrics.gap
            Choice { name: I18n.t("editor.undo"); icon: "undo"; enabled: Editor.history.past.length > 0; opacity: enabled ? 1 : .5; onClicked: { Editor.undo(); root.done(); } }
            Choice { name: I18n.t("editor.redo"); icon: "redo"; enabled: Editor.history.next.length > 0; opacity: enabled ? 1 : .5; onClicked: { Editor.redo(); root.done(); } }
        }
        Row {
            spacing: Metrics.gap
            Choice { name: I18n.t("editor.cancel"); icon: "close"; onClicked: Editor.cancel() }
            Choice { name: I18n.t("editor.save"); icon: "check"; on: true; onClicked: Editor.save() }
        }
    }
}
