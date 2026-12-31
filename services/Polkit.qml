pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// Answers "this needs administrator rights" requests from other programs.
Singleton {
    id: root
    property bool started: false
    function start(): void { started = Quickshell.env("MONOLIT_TEST") !== "1"; }
    readonly property var flow: agent.item?.flow ?? null
    readonly property bool active: agent.item?.isActive ?? false
    LazyLoader { id: agent; active: root.started; PolkitAgent {} }
}
