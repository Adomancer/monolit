pragma ComponentBehavior: Bound
import QtQuick
import qs.services

// Loads an animated look and gives it the song, or in the editor an example that repeats.
Loader {
    id: root
    property string look: "blocks"
    property string align: "top-left"
    property bool demo: false
    property var example: []               // texts of the example
    readonly property var lines: demo ? example.map((text, i) => ({ time: i * 3, text, words: text.split(" ").map((w, k) => ({ time: i * 3 + .3 + k * .45, end: i * 3 + .75 + k * .45, text: w + " " })) })) : Lyrics.lines
    property int turn: 0
    property double turned: Date.now()
    objectName: "stage"
    Timer { interval: 3000; repeat: true; running: root.demo; onTriggered: { root.turned = Date.now(); root.turn = (root.turn + 1) % Math.max(1, root.example.length); } }
    Connections { target: Media; function onAnchored(): void { (root.item as Kinetic)?.stir(); } }

    Component { id: blocks; Blocks {} }
    Component { id: giant; Giant {} }
    Component { id: pile; Pile {} }
    sourceComponent: ({ giant, pile })[look] ?? blocks
    onLoaded: {
        const k = item as Kinetic;
        k.clock = () => root.demo ? root.turn * 3 + (Date.now() - root.turned) / 1000 : Lyrics.clock();
        k.align = Qt.binding(() => root.align);
        k.running = Qt.binding(() => root.demo || Media.playing);
        k.lines = Qt.binding(() => root.lines);
        k.index = Qt.binding(() => root.demo ? root.turn : Lyrics.index);
    }
}
