import QtQuick
import qs.components
import qs.theme

// The first result as the dominant stone of the launcher.
Result {
    id: root
    implicitHeight: Metrics.launch

    Picture { id: image; item: root.modelData; ink: root.ink; size: Metrics.pick(Metrics.module, Metrics.module, Metrics.xxl); anchors { left: parent.left; top: parent.top; margins: Metrics.inset } }
    Label {
        anchors { left: image.right; leftMargin: Metrics.m; right: parent.right; rightMargin: Metrics.inset; verticalCenter: image.verticalCenter }
        text: root.modelData.detail ?? ""
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        strong: true
        color: root.ink
    }
    Display {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: Metrics.inset; rightMargin: Metrics.inset; bottomMargin: Metrics.s }
        text: root.modelData.name
        textFormat: Text.PlainText
        color: root.ink
        font.pixelSize: Fonts.huge
        height: Metrics.tile
        verticalAlignment: Text.AlignBottom
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Fonts.heading
        elide: Text.ElideRight
    }
}
