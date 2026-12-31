import QtQuick
import qs.services
import qs.theme

// A button in the bar. The whole height of the bar is clickable, not only the shape.
Item {
    id: root
    property color base: "transparent"
    property string name
    property string opens               // the panel it toggles
    property bool tall: false           // a stone of its own, as high as the bar
    property int inset: Metrics.cellPad
    // Carved, a panel grows out of its button, so that button lights up.
    readonly property bool on: Metrics.fused && opens !== "" && Panels.active === opens
    readonly property color ground: on ? Colors.accent : base
    readonly property color ink: ground.a > 0 && ground.hslLightness > .4 ? Colors.ink : Colors.paper
    default property alias content: row.data
    signal clicked
    signal menuRequested
    signal scrolled(delta: int)
    onClicked: if (opens) Panels.toggle(opens)

    implicitWidth: row.implicitWidth + inset * 2
    implicitHeight: Metrics.bar
    Accessible.role: Accessible.Button
    Accessible.name: name

    Rectangle {
        visible: color.a > 0             // see BarGroup
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.tall ? Metrics.bar : Metrics.cell
        radius: root.tall ? Metrics.radiusBar : Metrics.radiusCell
        color: hover.hovered ? Colors.lift(root.ground) : root.ground
    }
    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: Metrics.s
    }
    HoverHandler { id: hover }
    TapHandler { onTapped: root.clicked() }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.menuRequested() }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real rest: 0
        onWheel: event => {
            rest += event.angleDelta.y / 120;
            const whole = Math.trunc(rest);
            if (whole) { rest -= whole; root.scrolled(whole); }
        }
    }
}
