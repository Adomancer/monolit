import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

BarGroup {
    readonly property bool present: SystemTray.items.values.length > 0
    ground: Metrics.loose ? Colors.ground : "transparent"
    Repeater {
        model: SystemTray.items
        BarButton {
            id: item
            required property SystemTrayItem modelData
            name: modelData.tooltipTitle || modelData.title
            onClicked: if (modelData.onlyMenu) Panels.openTray(modelData); else modelData.activate()
            onMenuRequested: if (modelData.hasMenu) Panels.openTray(modelData)
            onScrolled: delta => modelData.scroll(delta, false)
            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: item.modelData.icon
                implicitSize: Fonts.icon
            }
        }
    }
}
