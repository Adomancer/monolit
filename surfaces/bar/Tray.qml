import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.components
import qs.theme

Row {
    Repeater {
        model: SystemTray.items
        BarButton {
            id: item
            required property SystemTrayItem modelData
            name: modelData.tooltipTitle || modelData.title
            onClicked: modelData.activate()
            onScrolled: delta => modelData.scroll(delta, false)
            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: item.modelData.icon
                implicitSize: Fonts.icon
            }
        }
    }
}
