import QtQuick
import qs.theme

// The title of a group, with an optional button or a quiet word at its end.
Item {
    id: root
    property string text
    property string action
    property string aside
    signal clicked
    implicitWidth: Metrics.inner
    implicitHeight: Metrics.heading
    Accessible.role: Accessible.Heading
    Accessible.name: text

    // On a slab the title sits low, closer to its own rows than to the block above.
    Item {
        id: line
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Metrics.row
        Display { anchors { left: parent.left; leftMargin: Metrics.rowInset; right: button.visible ? button.left : quiet.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: root.text; textFormat: Text.PlainText; font.pixelSize: Fonts.heading; fontSizeMode: Text.HorizontalFit; minimumPixelSize: Fonts.title; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
        Label { id: quiet; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } text: root.aside; color: Colors.muted }
        Press {
            id: button
            visible: root.action
            name: root.action
            base: Colors.inkRaised
            radius: Metrics.loose ? Metrics.pill(height) : Metrics.radiusButton
            anchors { right: parent.right; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
            width: caption.implicitWidth + Metrics.m * 2
            height: Metrics.module
            onClicked: root.clicked()
            Label { id: caption; anchors.centerIn: parent; text: root.action; strong: true }
        }
    }
}
