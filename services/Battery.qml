pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "../logic/battery.mjs" as Logic

// Warns once when the battery is low and once more when it is almost empty. The second one stays until the charger is in.
Singleton {
    id: root
    property bool started: false
    property int told: 0
    property int shown: 0               // the notification on screen, to take back once the charger is in
    readonly property bool onBattery: Power.hasBattery && UPower.onBattery
    readonly property int level: Logic.level(onBattery, Power.percent, Config.values["bar.lowBattery"])
    function start(): void { started = true; settle.restart(); }
    onLevelChanged: settle.restart()
    onOnBatteryChanged: settle.restart()
    // UPower sends the charger and the percentage one after the other.
    Timer { id: settle; interval: 1000; onTriggered: if (root.started) root.look() }

    function look(): void {
        const step = Logic.next(told, onBattery, level);
        told = step.told;
        // Also before the second warning: replacing a notification that has left the screen does not bring it back.
        if (shown && (!onBattery || step.warn)) { Notifs.withdraw(shown); shown = 0; }
        if (step.warn && Config.values["battery.warn"]) warn(step.warn);
    }
    function warn(level: int): void {
        const critical = level === 2, left = UPower.displayDevice.timeToEmpty;
        sender.command = ["notify-send", "-p", "-h", "boolean:x-monolit-passing:true", "-u", critical ? "critical" : "normal", "-a", "Monolit", "-i", Quickshell.shellPath("assets/logo/icon.svg"), "--",
            I18n.t(critical ? "battery.critical" : "battery.low", Power.percent), left >= 60 ? I18n.t("battery.plugLeft", Usage.span(left)) : I18n.t("battery.plug")];
        sender.running = true;
    }
    Process { id: sender; stdout: StdioCollector { onStreamFinished: root.shown = parseInt(text) || 0 } }
}
