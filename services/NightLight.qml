pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias on: sunset.running
    Process {
        id: sunset
        command: ["hyprsunset", "-t", `${Config.values["night.temperature"]}`]
    }
}
