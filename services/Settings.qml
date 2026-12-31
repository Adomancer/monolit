pragma Singleton
import QtQuick
import Quickshell
import qs.theme

Singleton {
    id: root
    property bool active: false
    property int group: 0               // the page, which outlives the window
    // Hyprland sizes the window when it opens, so a screen that changed needs a new one.
    function reopen(): void { active = false; again.restart(); }
    Timer { id: again; interval: Motion.settle; onTriggered: root.active = true }
}
