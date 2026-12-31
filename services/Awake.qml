pragma Singleton
import Quickshell

// Keeps the screen on. The bar holds the actual Wayland inhibitor.
Singleton {
    property bool on: false
}
