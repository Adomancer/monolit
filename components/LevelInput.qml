import QtQuick
import qs.theme

// Drag, scroll and arrow keys for a level. `inset` is where the thumb's centre stops at both ends.
MouseArea {
    id: root
    property real inset: 0
    property bool scrolls: true         // the wheel changes it; not where the wheel moves the page
    property bool pointed: false        // focused by the pointer, which needs no ring
    readonly property bool ringed: activeFocus && !pointed
    signal moved(fraction: real)
    signal stepped(delta: int)
    property real rest: 0
    function at(x: real): real { return Math.max(0, Math.min(1, (x - inset) / (width - inset * 2))); }
    activeFocusOnTab: true
    preventStealing: true
    onActiveFocusChanged: if (!activeFocus) pointed = false
    Keys.onLeftPressed: { pointed = false; stepped(-1); }
    Keys.onRightPressed: { pointed = false; stepped(1); }
    onPressed: mouse => { pointed = true; moved(at(mouse.x)); }
    onPositionChanged: mouse => moved(at(mouse.x))
    onWheel: event => {
        if (!scrolls) { event.accepted = false; return; }
        rest += event.angleDelta.y / 120;
        const whole = Math.trunc(rest);
        if (whole) { rest -= whole; stepped(whole); }
    }
}
