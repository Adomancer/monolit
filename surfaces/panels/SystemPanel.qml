import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.services
import qs.surfaces.notifications
import qs.theme

Page {
    ValueBlock {
        interactive: true
        value: Audio.muted ? I18n.t("osd.muted") : `${Audio.percent}`
        label: I18n.t("osd.volume")
        icon: Audio.icon
        fill: Audio.muted ? 0 : Audio.percent / 100
        fillColor: Audio.percent > 100 ? Colors.accent : Colors.paper
        onMoved: f => Audio.setPercent(Math.round(f * 100))
        onStepped: d => Audio.nudge(d)
    }
    ValueBlock {
        visible: Brightness.available
        interactive: true
        value: `${Brightness.percent}`
        label: I18n.t("osd.brightness")
        icon: "sun"
        fill: Brightness.percent / 100
        onMoved: f => Brightness.setPercent(Math.round(f * 100))
        onStepped: d => Brightness.nudge(d)
    }
    Grid {
        columns: 3
        spacing: Metrics.gap
        Tile { name: I18n.t("system.wifi"); icon: Network.wifiOn ? "wifiHigh" : "wifiSlash"; on: Network.wifiOn; onClicked: Network.setWifi(!Network.wifiOn) }
        Tile {
            readonly property var adapter: Bluetooth.defaultAdapter
            enabled: !!adapter
            name: I18n.t("system.bluetooth"); icon: "bluetooth"; on: adapter?.enabled ?? false
            onClicked: adapter.enabled = !adapter.enabled
        }
        Tile { name: I18n.t("system.night"); icon: "moon"; on: NightLight.on; onClicked: NightLight.on = !NightLight.on }
        Tile { name: I18n.t("system.dnd"); icon: Notifs.silent ? "bellSlash" : "bell"; on: Notifs.silent; onClicked: Config.set("notifications.dnd", !Notifs.silent) }
        Tile { name: I18n.t("system.awake"); icon: "coffee"; on: Awake.on; onClicked: Awake.on = !Awake.on }
        Tile {
            name: I18n.t("system.saver"); icon: "leaf"; on: PowerProfiles.profile === PowerProfile.PowerSaver
            onClicked: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver
        }
    }
    Heading {
        text: I18n.t("notifications.title")
        action: Notifs.history.length ? I18n.t("notifications.clear") : ""
        onClicked: Notifs.clear()
    }
    Note { visible: Notifs.history.length === 0; text: I18n.t("notifications.none") }
    Repeater {
        model: Notifs.history
        NotificationBlock { required property var modelData; note: modelData }
    }
}
