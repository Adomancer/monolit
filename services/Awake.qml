pragma Singleton
import QtQuick
import Quickshell

// Keeps the screen on. The bar holds the actual Wayland inhibitor.
Singleton {
    id: root
    property bool on: false
}
