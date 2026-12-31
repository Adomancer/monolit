import QtQuick
import qs.components
import qs.services
import qs.theme
import qs.widgets.lyrics

// Stack, strip and list are cards. Blocks, giant and pile are made of shapes of their own.
Widget {
    id: root
    Component.onCompleted: Lyrics.users++
    Component.onDestruction: Lyrics.users--
    readonly property bool staged: ["blocks", "giant", "pile"].includes(style)
    readonly property bool demo: sample && !(Lyrics.available && Media.playing)
    readonly property var lines: demo ? [1, 2, 3].map(i => ({ text: I18n.t(`lyrics.sample${i}`), time: i })) : Lyrics.lines
    readonly property int index: demo ? 1 : Lyrics.index
    readonly property bool present: demo || Lyrics.available && (Media.playing || locked)
    readonly property bool small: style === "strip" || style === "stack" && height < Metrics.module * 3 - Metrics.gap

    visible: present
    bare: staged
    pad: bare ? 0 : Metrics.cardPad
    title: small || staged ? "" : demo ? I18n.t("widget.lyrics") : Media.title
    glyph: small || staged ? "" : "microphone"
    onIndexChanged: if (style === "stack") enter.restart()
    // The new line rises into place; it does not fade.
    Item {
        anchors.fill: parent
        clip: !root.staged
        Loader {
            id: view
            width: parent.width
            height: parent.height
            active: root.present
            sourceComponent: root.staged ? stage : root.style === "strip" ? strip : root.style === "list" ? list : stack
        }
    }
    Move { id: enter; target: view; property: "y"; from: Metrics.m; to: 0; duration: Motion.line }

    component Now: LyricLine { line: root.lines[root.index] ?? { text: "" }; active: true; alignX: root.alignX; alignY: .5 }
    Component {
        id: stack
        Column {
            id: rows
            readonly property int side: Metrics.l
            spacing: Metrics.s
            Now { width: parent.width; height: parent.height - (next.visible ? rows.side + Metrics.s : 0); largest: Fonts.heading }
            Label { id: next; visible: rows.height >= Metrics.xxl * 2; width: parent.width; height: rows.side; text: root.lines[root.index + 1]?.text ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted; horizontalAlignment: root.centred ? Text.AlignHCenter : Text.AlignLeft }
        }
    }
    Component { id: strip; Now { largest: Fonts.large } }
    Component { id: list; LyricRows { row: Metrics.l + Metrics.s; tall: Metrics.xxl; alignX: root.alignX; lines: root.lines; index: root.index } }
    Component { id: stage; Stage { look: root.style; align: root.info.anchor; demo: root.demo; example: [1, 2, 3].map(i => I18n.t(`lyrics.sample${i}`)) } }
}
