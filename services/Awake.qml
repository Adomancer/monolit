pragma Singleton
import QtQuick
import Quickshell

// Keeps the screen on. The bar holds the actual Wayland inhibitor.
Singleton {
    id: root
    property bool on: false
    // Quickshell 0.3 frees an IdleMonitor in a singleton after the connection to the compositor is gone, and may crash on it:
    // the shell then comes back while it is being stopped. So `monolit stop` lets go of them first.
    property bool leaving: false
    Timer { interval: 5000; running: root.leaving; onTriggered: root.leaving = false } // still here, so keep watching
}
