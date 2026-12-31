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

    onIndexChanged: if (style !== "strip") enter.restart()
    Loader { id: view; width: root.width; height: root.height; active: root.present; sourceComponent: root.style === "stack" ? stack : root.style === "strip" ? strip : giant }
    // The new line rises into place; it does not fade.
    Move { id: enter; target: view; property: "y"; from: Metrics.l; to: 0; duration: Motion.line }

    Component {
        id: giant
        LyricLine { words: root.split(root.line); timed: !!root.line?.words; now: Lyrics.now; sung: root.text; waiting: root.soft; active: root.mark; alignX: root.alignX; alignY: root.alignY }
    }
    Component {
        id: stack
        Column {
            id: rows
            readonly property real unit: root.height / 6
            LyricLine { width: root.width; height: rows.unit; words: root.split(root.lines[root.index - 1]); sung: root.soft; waiting: root.soft; active: root.soft; alignX: root.alignX; alignY: 1; largest: Fonts.heading }
            LyricLine { width: root.width; height: rows.unit * 4; words: root.split(root.line); timed: !!root.line?.words; now: Lyrics.now; sung: root.text; waiting: root.soft; active: root.mark; alignX: root.alignX; alignY: .5 }
            LyricLine { width: root.width; height: rows.unit; words: root.split(root.lines[root.index + 1]); sung: root.soft; waiting: root.soft; active: root.soft; alignX: root.alignX; largest: Fonts.heading }
        }
    }
    Component {
        id: strip
        Rectangle {
            color: Colors.ink
            LyricLine { anchors { fill: parent; leftMargin: Metrics.l; rightMargin: Metrics.l } words: root.split(root.line); timed: !!root.line?.words; now: Lyrics.now; sung: Colors.paper; waiting: Colors.muted; active: Colors.accent; alignX: root.alignX; alignY: .5; largest: Fonts.heading }
        }
    }
}
