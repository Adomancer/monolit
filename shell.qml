//@ pragma ShellId monolit
import QtQuick
import Quickshell
import qs.services
import qs.surfaces.bar
import qs.surfaces.notifications
import qs.surfaces.osd
import qs.surfaces.panels
import qs.theme

ShellRoot {
    Binding { target: Colors; property: "accent"; value: Accent.value }
    Binding { target: Motion; property: "reduced"; value: Config.values["reduceMotion"] }

    Ipc {}
    Variants { model: Quickshell.screens; Bar {} }
    RightPanel {}
    Popups {}
    OsdWindow {}
}
