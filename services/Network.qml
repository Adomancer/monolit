pragma Singleton
import Quickshell
import Quickshell.Networking
import "../logic/status.mjs" as Status
import "../logic/networks.mjs" as Logic

Singleton {
    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var active: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property string icon: wired ? "network" : active ? Status.wifiIcon(active.signalStrength) : "wifiSlash"
    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property bool scanning: wifi?.scannerEnabled ?? false
    readonly property var networks: {
        const all = wifi?.networks.values ?? [];
        return Logic.sorted(all.map(n => ({ name: n.name, connected: n.connected, known: n.known, signal: n.signalStrength, source: n })));
    }
    function setWifi(on: bool): void { Networking.wifiEnabled = on; }
    // Scanning costs power, so only the network panel asks for it.
    function scan(on: bool): void { if (wifi) wifi.scannerEnabled = on; }
    function isOpen(n: var): bool { return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe; }
    function isEnterprise(n: var): bool { return [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192, WifiSecurityType.DynamicWep, WifiSecurityType.Leap].includes(n.security); }
    function isConnecting(n: var): bool { return n.state === ConnectionState.Connecting; }
    function wasPassword(reason: int): bool { return [ConnectionFailReason.NoSecrets, ConnectionFailReason.WifiAuthTimeout, ConnectionFailReason.WifiClientFailed, ConnectionFailReason.WifiClientDisconnected].includes(reason); }
    readonly property bool online: wired || !!active
}
