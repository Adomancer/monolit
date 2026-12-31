pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import "../logic/status.mjs" as Status

Singleton {
    readonly property var device: UPower.displayDevice
    readonly property bool hasBattery: device?.ready && device.isLaptopBattery
    readonly property int percent: Math.round((device?.percentage ?? 0) * 100)
    // Plugged in is not the same as charging: a worn battery can sit at "pending charge".
    readonly property bool charging: device?.state === UPowerDeviceState.Charging || device?.state === UPowerDeviceState.FullyCharged
    readonly property bool low: hasBattery && UPower.onBattery && percent <= Config.values["bar.lowBattery"]
    readonly property string icon: Status.batteryIcon(percent, charging, Config.values["bar.lowBattery"])
}
