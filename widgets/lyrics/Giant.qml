pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import qs.theme
import "../../logic/kinetic.mjs" as Logic

// One or two words at a time, as big as the card. Their letters roll in one after another and land on the beat, while
// colour wipes across the card for as long as they are sung. The next words start on the colour the last ones left.
Kinetic {
    id: root
    property var list: []
    property string key
    property bool flipped: false           // the card is accent and the wipe is ground
    property real done: 0
    property real born: 0
    property var now: null                 // { text, size, spots, width }
    property var before: null
    property var rolls: []                 // of each letter: 1 = below, 0 = in place, -1 = above
    property var gone: []
    readonly property real pad: Metrics.cardPad

    function refresh(): void { list = line ? Logic.phrases(Logic.pieces(line)) : []; if (now) now = set(now.text); }
    // Every letter where the font puts it, so kerning survives the rolling.
    function set(text: string): var {
        const caps = Array.from(text.toUpperCase()), wide = measure(text) || 1;
        const size = Math.max(1, Math.min((width - pad * 2) / 1.05 / wide, (height - pad) * .98));
        return { text, size, width: wide * size, letters: caps, spots: caps.map((_, i) => measure(caps.slice(0, i).join("")) * size) };
    }
    function step(dt: real, t: real, snap: bool): var {
        let k = 0;
        while (k + 1 < list.length && list[k + 1].show <= t) k++;
        const phrase = list[k] ?? null, id = phrase ? `${index}/${k}` : "";
        if (id !== key && width > 0) {
            key = id;
            before = now;
            gone = rolls;
            if (phrase && now) flipped = !flipped;
            now = phrase ? set(phrase.text) : null;
            rolls = now ? now.letters.map(() => ({ x: snap ? 0 : 1, v: 0 })) : [];
            born = done = 0;
        }
        born += dt;
        let moving = false;
        const roll = (all, to, gap, [omega, zeta]) => all.map((s, i) => {
            const late = !snap && born < i * gap;
            const n = snap ? { x: to, v: 0 } : late ? s : Logic.spring(s, to, dt, omega, zeta);
            if (late || n.x !== to || n.v !== 0) moving = true;
            return n;
        });
        rolls = roll(rolls, 0, Motion.stagger * .7, Motion.arrive);
        gone = roll(gone, -1, Motion.stagger * .35, Motion.leave);
        if (before && gone.every(s => s.x <= -1)) { before = null; gone = []; }
        if (!phrase) return [moving, -1];
        done = snap ? (t >= phrase.time ? 1 : 0) : Math.max(0, Math.min(1, (t - phrase.time) / Math.max(.05, phrase.end - phrase.time)));
        return [moving, t < phrase.time ? phrase.time : done < 1 ? t : list[k + 1]?.show ?? -1];
    }

    ClippingRectangle {
        id: card
        anchors.fill: parent
        radius: Math.min(Metrics.radiusSlab, height / 2)
        color: root.flipped ? Colors.accent : Colors.ground
        component Phrase: Item {
            id: phrase
            property var set: null
            property var rolls: []
            property color ink
            width: card.width
            height: card.height
            // It leans in while it is sung.
            scale: set === root.now ? 1 + .05 * root.done : 1.05
            Repeater {
                model: phrase.set?.letters ?? []
                Kinetic.Letters {
                    required property string modelData
                    required property int index
                    readonly property var roll: phrase.rolls[index] ?? null
                    x: (phrase.width - (phrase.set?.width ?? 0)) / 2 + (phrase.set?.spots[index] ?? 0)
                    y: (phrase.height - height) / 2 + (roll?.x ?? 1) * phrase.height
                    visible: Math.abs(roll?.x ?? 1) < 1
                    text: modelData
                    color: phrase.ink
                    font.pixelSize: Math.max(1, Math.floor(phrase.set?.size ?? 1))
                    // Speed stretches a letter, landing squeezes it back.
                    transform: Scale { origin.y: height / 2; yScale: 1 + Math.min(.4, Math.abs(roll?.v ?? 0) * .035) }
                }
            }
        }
        component Both: Item {
            id: both
            property color ink
            width: card.width
            height: card.height
            Phrase { set: root.before; rolls: root.gone; ink: both.ink }
            Phrase { set: root.now; rolls: root.rolls; ink: both.ink }
        }
        Both { ink: root.flipped ? Colors.accentInk : Colors.paper }
        Item {
            width: card.width * root.done
            height: card.height
            visible: width > 0
            clip: true
            // Opaque: the letters of the other colour lie below it.
            Rectangle { width: card.width; height: card.height; color: root.flipped ? Colors.ink : Colors.accent }
            Both { ink: root.flipped ? Colors.paper : Colors.accentInk }
        }
    }
}
