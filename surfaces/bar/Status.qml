import QtQuick
import Quickshell.Bluetooth
import qs.components
import qs.services
import qs.theme

// The state of the machine on one plate; each part opens its panel.
BarGroup {
    ground: Metrics.pick(Colors.inkRaised, "transparent", Colors.ink)
    plate: Metrics.fused ? Metrics.cell : Metrics.bar
    least: Metrics.loose ? Metrics.third : 0
    BarButton {
        id: network
        name: "network"
        opens: "network"
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Network.icon; color: Network.online || network.on ? network.ink : Colors.muted }
    }
    BarButton {
        visible: !!Bluetooth.defaultAdapter
        name: "bluetooth"
        onClicked: Panels.toggle("network")
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "bluetooth"; color: Bluetooth.defaultAdapter?.enabled ? Colors.paper : Colors.muted }
    }
    BarButton {
        id: battery
        visible: Power.hasBattery
        name: `battery ${Power.percent}`
        base: Power.low ? Colors.danger : "transparent"
        opens: "system"
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Power.icon; color: battery.ink }
        Display { anchors.verticalCenter: parent.verticalCenter; text: Power.percent; font.pixelSize: Fonts.bar; color: battery.ink }
    }
}
