import QtQuick
import Quickshell.Widgets
import qs.theme

// A giant word. With `hold`, it only fires after being held until it is full.
Item {
    id: root
    property string text
    property string hint
    property bool hold: false
    property bool dominant: false
    property real filled: 0
    signal fired
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text

    function press(): void {
        forceActiveFocus();
        if (hold) { back.stop(); fill.start(); } else fired();
    }
    function release(): void { if (fill.running) { fill.stop(); back.start(); } }
    Keys.onPressed: event => {
        if (![Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) return;
        event.accepted = true;
        if (!event.isAutoRepeat) press();
    }
    Keys.onReleased: event => { if (!event.isAutoRepeat) release(); }

    NumberAnimation { id: fill; target: root; property: "filled"; to: 1; duration: Motion.hold; onFinished: { root.filled = 0; root.fired(); } }
    Move { id: back; target: root; property: "filled"; to: 0; duration: Motion.exit }

    component Face: Item {
        id: face
        property color ink
        width: root.width
        height: root.height
        Display { anchors { left: parent.left; leftMargin: Metrics.inset; right: root.hold ? hint.left : parent.right; rightMargin: root.hold ? Metrics.m : Metrics.inset; verticalCenter: parent.verticalCenter } fontSizeMode: Text.HorizontalFit; verticalAlignment: Text.AlignVCenter; minimumPixelSize: Fonts.title; text: root.text; color: face.ink; font.pixelSize: root.dominant ? Fonts.poster / 2 : Fonts.hero }
        Label { id: hint; anchors { right: parent.right; top: parent.top; topMargin: Metrics.inset; rightMargin: Metrics.inset } text: root.hint; strong: true; color: face.ink; visible: root.hold }
    }
    readonly property bool lit: mouse.containsMouse || activeFocus
    ClippingRectangle {
        anchors.fill: parent
        radius: Math.min(Metrics.radius, height / 2)
        color: root.lit ? Colors.paper : Colors.block
        Face { ink: root.lit ? Colors.ink : Colors.paper }
        Rectangle { width: Math.round(root.width * root.filled); height: root.height; color: Colors.danger; clip: true; Face { ink: Colors.ink } }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onPressed: root.press(); onReleased: root.release(); onExited: root.release() }
}
