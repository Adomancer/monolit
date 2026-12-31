import QtQuick
import qs.theme

// A column of stones that scrolls when it does not fit, and keeps the focused item in view.
Flickable {
    id: root
    default property alias content: column.data
    readonly property alias stones: column
    readonly property int edge: Metrics.loose ? Metrics.gap : 0     // free space above and below the column
    anchors.fill: parent
    implicitHeight: column.implicitHeight
    contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: contentHeight > height
    interactive: contentHeight > height

    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        let item = focused;
        while (item && item !== column) item = item.parent;
        if (!item) return;
        const y = focused.mapToItem(column, 0, 0).y;
        if (y - edge < contentY) contentY = Math.max(0, y - edge);
        else if (y + focused.height + edge > contentY + height) contentY = Math.max(0, Math.min(contentHeight - height, y + focused.height + edge - height));
    }
    Column { id: column; width: parent.width; topPadding: root.edge; bottomPadding: root.edge; spacing: Metrics.gap }
}
