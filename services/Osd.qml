pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Decides what the OSD says and for how long. Drawing is up to surfaces/osd.
Singleton {
    id: root
    property bool showing: false
    property string kind: "volume"
    property string monitor: ""
    property bool capsLock: false

    function show(what: string): void {
        if (!Config.values["osd.enabled"] || what === "capsLock" && !Config.values["osd.capsLock"]) return;
        if (!showing) monitor = Hyprland.focusedMonitor?.name ?? "";
        kind = what;
        showing = true;
        hide.restart();
    }
    Timer { id: hide; interval: Config.values["osd.timeout"]; onTriggered: root.showing = false }

    Connections {
        target: Audio
        function onVolumeTouched(): void { root.show("volume"); }
        function onMicTouched(): void { root.show("microphone"); }
    }
    Connections {
        target: Brightness
        function onTouched(): void { root.show("brightness"); }
    }
    // The keyboard LED is the truth; a key bind asks for the read.
    function readCapsLock(): void { led.running = true; }
    Process {
        id: led
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null | sort -n | tail -1"]
        stdout: StdioCollector { onStreamFinished: { root.capsLock = parseInt(text) > 0; root.show("capsLock"); } }
    }
}
