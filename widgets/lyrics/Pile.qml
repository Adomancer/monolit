pragma ComponentBehavior: Bound
import QtQuick
import qs.theme
import qs.widgets
import "../../logic/kinetic.mjs" as Logic

// A pile of slabs, one per line. A new line pushes the older ones up, where they shrink until they are gone.
Kinetic {
    id: root
    property var at: ({ x: -1, v: 0 })     // the line at the bottom, also halfway between two
    property bool placed: false
    readonly property int count: 5
    readonly property int first: Math.floor(at.x) - 2
    readonly property real gap: Metrics.gap
    readonly property real room: height - gap * 2

    function step(dt: real, t: real, snap: bool): var {
        // A jump far away comes from the nearest side.
        if (snap || !placed) at = { x: index, v: 0 };
        else {
            const from = Math.abs(index - at.x) > 2 ? { x: index - Math.sign(index - at.x), v: 0 } : at;
            at = Logic.spring(from, index, dt, ...Motion.stack);
        }
        placed = true;
        return [at.x !== index || at.v !== 0, -1];
    }
    // From the bottom of the pile to the bottom of line n.
    function below(n: int): real {
        let y = 0;
        for (let i = n + 1; i <= first + count; i++) { const s = Logic.share(i - at.x); y += s * room + gap * Math.min(1, s / .15); }
        return y;
    }
    Repeater {
        model: root.count
        Item {
            id: place
            required property int index
            // Every slab keeps its line until it is out of sight, then takes the next one.
            readonly property int n: root.first + ((index - root.first) % root.count + root.count) % root.count
            readonly property real part: Logic.share(n - root.at.x)
            readonly property real near: Math.max(0, Math.min(1, 1 - Math.abs(n - root.at.x)))
            readonly property var line: root.lines[n] ?? null
            readonly property real full: .6 * root.room
            width: root.width
            height: part * root.room
            y: root.height - root.below(n) - height
            visible: !!line && height > 1
            // Accent leaves a line the way it leaves a block: swept out to the right.
            readonly property real swept: n > root.at.x ? 1 : Math.min(1, near * 1.12)
            Rectangle { anchors.fill: parent; radius: Math.min(Metrics.radius, height / 2); color: Colors.ground; visible: place.swept < 1 }
            Words { slab: place; visible: place.swept < 1; active: false; waiting: Colors.muted }
            Item {
                width: parent.width * place.swept
                height: parent.height
                x: parent.width - width
                visible: width > 1
                clip: true
                Rectangle { anchors.fill: parent; radius: Math.min(Metrics.radius, height / 2); color: Colors.accent }
                Words { slab: place; x: pad - parent.x; active: place.n === root.index; waiting: active ? Qt.alpha(Colors.accentInk, .42) : Colors.accentInk }
            }
        }
    }
    component Words: LyricLine {
        property var slab
        readonly property real pad: Metrics.cardPad
        // On one row, unless that makes it small.
        readonly property real single: width / Math.max(.1, root.measure(line?.text ?? ""))
        x: pad
        y: (slab.height - height) / 2
        width: root.width - pad * 2
        height: single > slab.full * .3 ? Math.min(slab.full - pad, Math.ceil(single * leading)) : slab.full - pad
        transformOrigin: Item.Left
        scale: Math.min(1, slab.height * .72 / Math.max(1, tall))
        fluid: true
        line: slab.line
        running: root.running
        clock: root.clock
        alignY: .5
        largest: Fonts.poster
        sung: Colors.accentInk
        current: Colors.accentInk
    }
}
