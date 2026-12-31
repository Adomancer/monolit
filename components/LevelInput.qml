import QtQuick
import qs.theme

// Drag, scroll and arrow keys for a block that shows a level.
MouseArea {
    id: root
    signal moved(fraction: real)
    signal stepped(delta: int)
    property real rest: 0
    activeFocusOnTab: true
    preventStealing: true
    Keys.onLeftPressed: stepped(-1)
    Keys.onRightPressed: stepped(1)
    onPressed: mouse => moved(Math.max(0, Math.min(1, mouse.x / width)))
    onPositionChanged: mouse => moved(Math.max(0, Math.min(1, mouse.x / width)))
    onWheel: event => {
        rest += event.angleDelta.y / 120;
        const whole = Math.trunc(rest);
        if (whole) { rest -= whole; stepped(whole); }
    }
    Rectangle { visible: root.activeFocus && !root.pressed; width: Metrics.xs; height: parent.height; color: Colors.accent }
}
