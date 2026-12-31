import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// One result. The best match is a giant block, the rest are rows.
Rectangle {
    id: root
    required property var modelData
    required property int index
    readonly property bool giant: index === 0
    readonly property bool current: ListView.isCurrentItem
    readonly property color ink: current ? Colors.onAccent : Colors.paper
    signal picked
    signal pointed

    width: Metrics.panel
    height: giant ? Metrics.block : Metrics.row
    color: current ? Colors.accent : Colors.inkRaised
    Accessible.role: Accessible.ListItem
    Accessible.name: modelData.name

    component Picture: Item {
        id: picture
        property int size
        width: size
        height: size
        readonly property string path: root.modelData.picture ? Quickshell.iconPath(root.modelData.picture, true) : ""
        IconImage { anchors.fill: parent; source: picture.path; visible: picture.path }
        Icon { anchors.centerIn: parent; visible: !picture.path; name: root.modelData.icon ?? "appWindow"; color: root.ink; font.pixelSize: picture.size }
    }
    Loader { anchors.fill: parent; sourceComponent: root.giant ? big : small }
    Component {
        id: big
        Item {
            Label { id: detail; anchors { left: parent.left; leftMargin: Metrics.l; right: image.left; rightMargin: Metrics.m; top: parent.top; topMargin: Metrics.m } text: root.modelData.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.ink }
            Picture { id: image; size: Fonts.large; anchors { right: parent.right; rightMargin: Metrics.l; top: parent.top; topMargin: Metrics.m } }
            Display {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: Metrics.l; rightMargin: Metrics.l; bottomMargin: Metrics.s }
                text: root.modelData.name
                textFormat: Text.PlainText
                color: root.ink
                font.pixelSize: Fonts.hero
                height: Fonts.hero * 1.2
                verticalAlignment: Text.AlignBottom
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: Fonts.heading
                elide: Text.ElideRight
            }
        }
    }
    Component {
        id: small
        Item {
            Picture { id: image; size: Fonts.large; anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter } }
            Label { anchors { left: image.right; leftMargin: Metrics.m; right: detail.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: root.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.ink; strong: root.current }
            Label { id: detail; anchors { right: parent.right; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } width: Math.min(implicitWidth, Metrics.panel / 3); horizontalAlignment: Text.AlignRight; text: root.modelData.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.current ? root.ink : Colors.muted }
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        // Only real movement selects, so opening the panel under the pointer changes nothing.
        property point last: Qt.point(-1, -1)
        onPositionChanged: mouse => {
            const here = mapToGlobal(mouse.x, mouse.y);
            if (last.x >= 0 && (here.x !== last.x || here.y !== last.y)) root.pointed();
            last = here;
        }
        onExited: last = Qt.point(-1, -1)
        onClicked: root.picked()
    }
}
