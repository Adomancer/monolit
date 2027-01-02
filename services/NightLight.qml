pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/night.mjs" as Logic

// Warmer colours, by hand or by the clock. A choice by hand holds until the schedule's next turn, also after a restart.
Singleton {
    id: root
    property bool started: false
    property bool failed: false          // hyprsunset is missing or another one runs
    property var hand: Logic.parse("")
    readonly property var plan: ({ schedule: Config.values["night.schedule"], from: Config.values["night.from"], to: Config.values["night.to"] })
    readonly property bool wanted: Logic.isOn(clock.date, hand, plan)
    readonly property bool on: started && wanted && !failed
    readonly property int temperature: Config.values["night.temperature"]
    function start(): void { started = true; }
    function toggle(): void {
        const next = !on;
        failed = false;
        hand = { on: next, at: Date.now(), key: Logic.key(plan) };
        file.setText(JSON.stringify(hand) + "\n");
    }
    onWantedChanged: failed = false
    // It reads the temperature only when it starts, so a running one is told.
    onTemperatureChanged: if (sunset.running) tell.restart()
    Timer { id: tell; interval: 100; onTriggered: if (sunset.running) Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", `${root.temperature}`]) }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    Process {
        id: sunset
        running: root.on
        // Ends with the shell, also after a crash: one left over would keep the next from starting.
        command: ["setpriv", "--pdeathsig", "TERM", "hyprsunset", "-t", `${root.temperature}`]
        onExited: code => { if (root.on) { root.failed = true; console.warn("hyprsunset ended by itself:", code); } }
    }
    FileView {
        id: file
        path: `${Paths.state}/night.json`
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: root.hand = Logic.parse(text())
        onSaveFailed: console.warn("night.json could not be saved")
    }
}
