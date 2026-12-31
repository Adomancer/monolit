import QtQuick
import Quickshell.Bluetooth
import qs.components
import qs.services
import qs.theme

Row {
    BarButton {
        name: "network"
        onClicked: Panels.toggle("network")
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Network.icon; color: Network.online ? Colors.paper : Colors.muted }
    }
    BarButton {
        visible: !!Bluetooth.defaultAdapter
        name: "bluetooth"
        onClicked: Panels.toggle("network")
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "bluetooth"; color: Bluetooth.defaultAdapter?.enabled ? Colors.paper : Colors.muted }
    }
    BarButton {
        visible: Power.hasBattery
        name: `battery ${Power.percent}`
        base: Power.low ? Colors.danger : "transparent"
        onClicked: Panels.toggle("system")
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Power.icon; color: Power.low ? Colors.ink : Colors.paper }
        Label { anchors.verticalCenter: parent.verticalCenter; text: Power.percent; strong: Power.low; color: Power.low ? Colors.ink : Colors.paper }
    }
}
