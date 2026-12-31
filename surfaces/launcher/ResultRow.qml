import QtQuick
import qs.components
import qs.theme

// One of the other results, as a row inside their stone.
Result {
    id: root
    required property int index
    ground: Colors.row
    width: Metrics.inner
    height: Metrics.row
    radius: Math.min(Metrics.radiusRow, height / 2)

    Picture { id: image; item: root.modelData; ink: root.ink; size: Fonts.large; anchors { left: parent.left; leftMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } }
    Label { anchors { left: image.right; leftMargin: Metrics.m; right: detail.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: root.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.ink; strong: true }
    Label { id: detail; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } width: Math.min(implicitWidth, Metrics.third); horizontalAlignment: Text.AlignRight; text: root.modelData.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: root.current ? root.ink : Colors.muted }
}
