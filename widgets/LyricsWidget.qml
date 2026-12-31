import QtQuick
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    Component.onCompleted: Lyrics.users++
    Component.onDestruction: Lyrics.users--
    readonly property bool demo: sample && !Lyrics.lines.length
    readonly property var lines: demo ? [I18n.t("lyrics.sample1"), I18n.t("lyrics.sample2"), I18n.t("lyrics.sample3")].map((text, i) => ({ text, words: null, time: i, end: i + 1 })) : Lyrics.lines
    readonly property int index: demo ? 1 : Lyrics.index
    readonly property var line: lines[index] ?? null
    readonly property bool present: !!line?.text && (demo || Media.playing || locked || sample)
    function split(l: var): var { return l?.words ?? (l?.text ?? "").split(/\s+/).filter(w => w).map(text => ({ text, start: 0, end: 0 })); }

    visible: present
    readonly property bool small: style === "strip" || height < Metrics.module * 3 - Metrics.gap
    title: small ? "" : demo ? I18n.t("widget.lyrics") : Media.title
    glyph: small ? "" : "microphone"
    onIndexChanged: if (style !== "strip") enter.restart()
    // The new line rises into place; it does not fade.
    Item { anchors.fill: parent; clip: true; Loader { id: view; width: parent.width; height: parent.height; active: root.present; sourceComponent: root.style === "strip" ? strip : stack } }
    Move { id: enter; target: view; property: "y"; from: Metrics.m; to: 0; duration: Motion.line }

    component Now: LyricLine { words: root.split(root.line); timed: !!root.line?.words; now: Lyrics.now; sung: Colors.paper; waiting: Colors.muted; active: Colors.accent; alignX: root.alignX; alignY: .5 }
    Component {
        id: stack
        Column {
            id: rows
            readonly property int side: Metrics.l
            spacing: Metrics.s
            component Beside: Label { property var line; width: parent.width; height: rows.side; text: line?.text ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted; horizontalAlignment: root.centred ? Text.AlignHCenter : Text.AlignLeft }
            Now { width: parent.width; height: parent.height - (next.visible ? rows.side + Metrics.s : 0); largest: Fonts.heading }
            Beside { id: next; visible: rows.height >= Metrics.xxl * 2; line: root.lines[root.index + 1] }
        }
    }
    Component { id: strip; Now { largest: Fonts.large } }
}
