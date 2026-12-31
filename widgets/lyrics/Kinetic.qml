import QtQuick
import qs.components
import qs.theme

// The base of the animated lyrics. A look says where everything should be at this moment of the song (step) and springs
// chase that, so a pause, a jump or a quick word never breaks a movement. It sleeps when nothing moves or is sung.
Item {
    id: root
    property var lines: []
    property int index: -1
    property bool running: false
    property var clock: () => 0
    property string align: "top-left"      // of the widget on the screen
    property bool awake: false
    readonly property var line: lines[index] ?? null

    component Letters: Display { renderType: Text.QtRendering; textFormat: Text.PlainText }
    function measure(text: string): real { return metrics.advanceWidth(text.toUpperCase()) / 100; }
    function mix(a: color, b: color, f: real): color {
        const g = Math.max(0, Math.min(1, f)), e = 1 - g;
        return Qt.rgba(a.r * e + b.r * g, a.g * e + b.g * g, a.b * e + b.b * g, a.a * e + b.a * g);
    }
    // One look overrides these two. step returns [still moving, when the next thing happens (-1 = never)].
    function refresh(): void {}
    function step(dt: real, t: real, snap: bool): var { return [false, -1]; }

    function run(dt: real): void {
        const t = clock(), [moving, next] = step(dt, t, Motion.reduced);
        if (!Motion.reduced && (moving || running && next >= 0 && next <= t)) return;
        awake = false;
        if (running && next >= 0) { wake.interval = Math.max(8, Math.ceil((next - t) * 1000)); wake.restart(); }
    }
    function stir(): void { wake.stop(); if (Motion.reduced) run(0); else awake = true; }
    onLineChanged: { refresh(); stir(); }
    onRunningChanged: stir()
    onWidthChanged: { refresh(); stir(); }
    onHeightChanged: { refresh(); stir(); }
    Component.onCompleted: { refresh(); stir(); }
    Timer { id: wake; onTriggered: root.stir() }
    FrameAnimation { running: root.awake && root.visible; onTriggered: root.run(Math.min(.05, frameTime)) }
    FontMetrics { id: metrics; font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: 100 } } // token-ok: measuring size
}
