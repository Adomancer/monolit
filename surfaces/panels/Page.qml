import QtQuick
import qs.theme

// A column that scrolls when it does not fit, and keeps the focused item in view.
Flickable {
    id: root
    default property alias content: column.data
    anchors.fill: parent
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
        if (y < contentY) contentY = y;
        else if (y + focused.height > contentY + height) contentY = Math.min(contentHeight - height, y + focused.height - height);
    }
    Column { id: column; width: parent.width; spacing: Metrics.gap }
}
