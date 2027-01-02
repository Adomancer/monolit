pragma ComponentBehavior: Bound
import QtQuick
import qs.theme
import "../../logic/kinetic.mjs" as Logic

// A wall of blocks, one per word. The word being sung swells into a pill of accent while its neighbours make room;
// a note that is held pushes harder and harder.
Kinetic {
    id: root
    property int shown: -2
    property bool second: false
    readonly property Wall page: second ? b : a

    function refresh(): void {
        if (width <= 0 || height <= 0) return;
        // The same line, only its word times have just arrived or the box has changed: no new page.
        if (index !== shown) { page.leave(); second = !second; page.born = 0; }
        page.build(line, index === shown);
        shown = index;
    }
    function step(dt: real, t: real, snap: bool): var {
        const old = (second ? a : b).step(dt, t, snap), now = page.step(dt, t, snap);
        return [old[0] || now[0], now[1]];
    }

    component Word: Kinetic.Letters {
        property Item block
        property real size
        property real force
        x: (block.width - width) / 2
        y: (block.height - height) / 2
        font.pixelSize: Math.max(1, Math.floor(size))
        scale: 1 + .1 * force
    }
    component Wall: Item {
        id: wall
        property var units: []
        property var widths: []
        property var plan: ({ size: 1, rows: [], tall: 0 })
        property var force: []
        property var grown: []
        property var cells: []
        property bool out: false
        property real born: 0
        anchors.fill: parent

        function leave(): void { out = true; born = 0; }
        function build(line: var, keep: bool): void {
            const list = line ? Logic.units(Logic.pieces(line)) : [], wide = list.map(u => root.measure(u.text));
            const same = keep && list.length === units.length;
            cells = [];
            widths = wide;
            plan = Logic.plan(wide, width, height, Metrics.gap, Metrics.px(124));
            if (!same) { force = list.map(() => ({ x: 0, v: 0 })); grown = list.map(() => ({ x: keep ? 1 : 0, v: 0 })); }
            units = list;
            out = false;
        }
        function step(dt: real, t: real, snap: bool): var {
            if (!units.length) return [false, -1];
            born += dt;
            let moving = false, next = -1;
            const go = (s, to, [omega, zeta]) => {
                const n = snap ? { x: to, v: 0 } : Logic.spring(s, to, dt, omega, zeta);
                if (n.v !== 0 || n.x !== to) moving = true;
                return n;
            };
            force = force.map((s, i) => go(s, out ? 0 : Logic.push(units[i], t), Motion.push));
            grown = grown.map((s, i) => {
                const late = !snap && born < i * Motion.stagger * (out ? .4 : 1);
                if (late) moving = true;
                return late ? s : go(s, out ? 0 : 1, out ? Motion.leave : Motion.arrive);
            });
            const places = Logic.flex(plan, widths, force.map(s => s.x), width, Metrics.gap);
            const top = (height - plan.tall) * (root.align.startsWith("top") ? 0 : root.align.startsWith("bottom") ? 1 : .5);
            cells = places.map((c, i) => {
                const u = units[i], f = Math.max(0, Math.min(1, force[i].x));
                if (next < 0 && u.end > t) next = u.time > t || snap ? Math.max(u.time, snap && u.time <= t ? u.end : 0) : t;
                return { x: c.x, y: c.y + top, w: c.w, h: c.h, grown: Math.max(0, grown[i].x), force: force[i].x, heat: Math.min(1, f * 2.2), done: snap ? (t >= u.time ? 1 : 0) : Logic.progress(u, t) };
            });
            if (out && !moving) { units = []; cells = []; }
            return [moving, out ? -1 : next];
        }
        Repeater {
            model: wall.units
            Item {
                id: cell
                required property var modelData
                required property int index
                readonly property var c: wall.cells[index] ?? null
                readonly property real round: c ? Math.min(Metrics.radius, height / 2) * (1 - c.heat) + Metrics.pill(height) * c.heat : 0
                visible: !!c && c.grown > .01
                x: c?.x ?? 0
                y: (c?.y ?? 0) + (1 - (c?.grown ?? 0)) * height * .5
                width: c?.w ?? 0
                height: c?.h ?? 0
                scale: c?.grown ?? 0
                Rectangle { anchors.fill: parent; radius: cell.round; color: Colors.ground }
                Word { block: cell; text: cell.modelData.text; size: wall.plan.size; force: cell.c?.force ?? 0; color: (cell.c?.done ?? 0) < 1 ? Colors.muted : Colors.paper }
                // The colour comes in as a ball at the left, stretches over the word, and is passed on at the right.
                Item {
                    id: fill
                    readonly property real done: cell.c?.done ?? 0
                    readonly property real heat: cell.c?.heat ?? 0
                    readonly property real ball: Math.min(cell.height, cell.width)
                    readonly property real size: done < 1 ? Math.max(heat, done) : Math.min(1, heat * 1.6)
                    width: (ball + (cell.width - ball) * (done < 1 ? done : heat)) * size
                    height: cell.height
                    x: done < 1 ? 0 : cell.width - width
                    visible: heat > .01 && width > 1 && (done > 0 || heat > 0)
                    clip: true
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: parent.height * fill.size
                        radius: Math.min(Metrics.pill(height), cell.round + (cell.height / 2 - cell.round) * (1 - fill.size))
                        color: Colors.accent
                    }
                    Word { block: cell; text: cell.modelData.text; size: wall.plan.size; force: cell.c?.force ?? 0; x: (cell.width - width) / 2 - fill.x; color: Colors.accentInk }
                }
            }
        }
    }
    Wall { id: a }
    Wall { id: b }
}
