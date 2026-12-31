pragma Singleton
import Quickshell
import Quickshell.Networking
import "../logic/status.mjs" as Status

Singleton {
    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var active: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property string icon: wired ? "network" : active ? Status.wifiIcon(active.signalStrength) : "wifiSlash"
    readonly property bool online: wired || !!active
}
