import QtQuick
import Quickshell.Bluetooth
import qs.components
import qs.services
import qs.theme
import "../../logic/status.mjs" as Status

Page {
    id: root
    property string asking      // the network whose password field is open
    property string problem
    property var trying: null
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: (adapter?.devices.values ?? []).filter(d => d.name && (d.paired || d.connected || adapter.discovering))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))

    Component.onCompleted: Network.scan(true)
    Component.onDestruction: { Network.scan(false); if (adapter?.discovering) adapter.discovering = false; }

    function choose(n: var): void {
        problem = "";
        if (n.connected) { n.disconnect(); return; }
        if (Network.isEnterprise(n) && !n.known) { asking = ""; problem = I18n.t("network.enterprise"); return; }
        if (n.known || Network.isOpen(n)) { asking = ""; trying = n; n.connect(); return; }
        asking = asking === n.name ? "" : n.name;
    }
    Connections {
        target: root.trying
        ignoreUnknownSignals: true
        function onConnectionFailed(reason: int): void {
            const secret = Network.wasPassword(reason) && !Network.isOpen(root.trying);
            root.problem = I18n.t(secret ? "network.wrongPassword" : "network.failed");
            if (secret) root.asking = root.trying.name;
        }
        function onConnectedChanged(): void { if (root.trying?.connected) { root.problem = ""; root.asking = ""; } }
    }

    ListRow { visible: Network.wired; implicitWidth: Metrics.column; on: true; icon: "network"; name: I18n.t("network.wired"); detail: I18n.t("network.connected") }
    Group {
        Heading {
            text: I18n.t("network.wifi")
            action: I18n.t(Network.wifiOn ? "osd.on" : "osd.off")
            onClicked: Network.setWifi(!Network.wifiOn)
        }
        Note { visible: !Network.wifiOn || Network.networks.length === 0; text: I18n.t(Network.wifiOn ? "network.none" : "network.off") }
        Note { visible: root.problem; text: root.problem; color: Colors.danger }
        Repeater {
            // Names as keys, so a new scan result does not close the password field.
            model: Network.wifiOn ? Network.networks.length : 0
            Column {
                id: entry
                required property int index
                readonly property var info: Network.networks[index]
                readonly property var net: info?.source
                width: Metrics.inner
                spacing: Metrics.xs
                ListRow {
                    on: entry.info?.connected ?? false
                    icon: Status.wifiIcon(entry.info?.signal ?? 0)
                    name: entry.info?.name ?? ""
                    detail: !entry.net ? "" : on ? I18n.t("network.connected") : Network.isConnecting(entry.net) ? I18n.t("network.connecting") : entry.net.known ? I18n.t("network.saved") : Network.isOpen(entry.net) ? I18n.t("network.open") : ""
                    onClicked: root.choose(entry.net)
                }
                Loader {
                    active: root.asking !== "" && root.asking === entry.info?.name
                    visible: active
                    sourceComponent: Field {
                        inside: true
                        secret: true
                        placeholder: I18n.t("network.password")
                        Component.onCompleted: focusInput()
                        onCancelled: root.asking = ""
                        onAccepted: password => {
                            if (password.length < 8) { root.problem = I18n.t("network.wrongPassword"); return; }
                            root.problem = "";
                            root.trying = entry.net;
                            entry.net.connectWithPsk(password);
                            text = "";
                        }
                    }
                }
            }
        }
    }
    Group {
        visible: !!root.adapter
        Heading {
            text: I18n.t("network.bluetooth")
            action: !root.adapter?.enabled ? I18n.t("osd.off") : I18n.t(root.adapter.discovering ? "bluetooth.searching" : "bluetooth.search")
            onClicked: if (root.adapter.enabled) root.adapter.discovering = !root.adapter.discovering; else root.adapter.enabled = true
        }
        Note { visible: !!root.adapter?.enabled && root.devices.length === 0; text: I18n.t("bluetooth.none") }
        Repeater {
            model: root.adapter?.enabled ? root.devices : []
            ListRow {
                id: device
                required property var modelData
                on: modelData.connected
                icon: ({ "audio-headset": "headphones", "audio-headphones": "headphones", "input-mouse": "mouse", "input-keyboard": "keyboard", "input-gaming": "gamepad", "phone": "phone" })[modelData.icon] ?? "bluetooth"
                name: modelData.name
                detail: modelData.state === BluetoothDeviceState.Connecting || modelData.pairing ? I18n.t("network.connecting")
                    : modelData.connected ? (modelData.batteryAvailable ? `${Math.round(modelData.battery * 100)}` : I18n.t("network.connected"))
                    : modelData.paired ? "" : I18n.t("bluetooth.pair")
                onClicked: if (modelData.connected) modelData.disconnect(); else if (modelData.paired) modelData.connect(); else { modelData.trusted = true; modelData.pair(); }
            }
        }
    }
}
