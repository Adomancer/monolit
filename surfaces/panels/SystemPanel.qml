import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.services
import qs.surfaces.notifications
import qs.theme

Page {
    ValueBlock {
        dominant: true
        interactive: true
        value: Audio.muted ? I18n.t("osd.muted") : `${Audio.percent}`
        label: I18n.t("osd.volume")
        icon: Audio.icon
        fill: Audio.muted ? 0 : Audio.percent / 100
        over: Audio.percent > 100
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
    // Loose stones come in different sizes; on a slab the tiles make an even grid.
    Flow {
        width: Metrics.column
        spacing: Metrics.gap
        component Small: Tile { implicitWidth: Metrics.loose ? Metrics.quarter : Metrics.third }
        Tile {
            implicitWidth: Metrics.loose ? Metrics.twoThirds : Metrics.third
            name: I18n.t("system.wifi"); icon: Network.wifiOn ? "wifiHigh" : "wifiSlash"; on: Network.wifiOn
            detail: Metrics.loose ? I18n.t(on ? "osd.on" : "osd.off") : ""
            onClicked: Network.setWifi(!Network.wifiOn)
        }
        Tile {
            readonly property var adapter: Bluetooth.defaultAdapter
            enabled: !!adapter
            name: I18n.t("system.bluetooth"); icon: "bluetooth"; on: adapter?.enabled ?? false
            onClicked: adapter.enabled = !adapter.enabled
        }
        Small { name: I18n.t("system.night"); icon: "moon"; on: NightLight.on; onClicked: NightLight.on = !NightLight.on }
        Small { name: I18n.t("system.dnd"); icon: Notifs.silent ? "bellSlash" : "bell"; on: Notifs.silent; onClicked: Config.set("notifications.dnd", !Notifs.silent) }
        Small { name: I18n.t("system.awake"); icon: "coffee"; on: Awake.on; onClicked: Awake.on = !Awake.on }
        Small {
            name: I18n.t("system.saver"); icon: "leaf"; on: PowerProfiles.profile === PowerProfile.PowerSaver
            onClicked: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver
        }
    }
    Group {
        Heading {
            text: I18n.t("notifications.title")
            action: Notifs.history.length ? I18n.t("notifications.clear") : ""
            aside: Notifs.history.length ? "" : I18n.t("notifications.none")
            onClicked: Notifs.clear()
        }
    }
    Repeater {
        model: Notifs.history
        NotificationBlock { required property var modelData; note: modelData }
    }
}
