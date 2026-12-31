import QtQuick
import Quickshell
import Quickshell.Wayland
// Tembus klik, supaya prototipe tidak mengganggu kerja.
PanelWindow {
    property string nama: "x"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-proto-" + nama
}
