pragma Singleton
import Quickshell

// Everything sits on a 40 px module.
Singleton {
    readonly property int module: 40
    readonly property int panel: module * 12
    readonly property int block: module * 4
    readonly property int tile: module * 3
    readonly property int strip: module * 6
    readonly property int row: 56
    readonly property int gap: 2          // between blocks
    readonly property int xs: 4
    readonly property int s: 8
    readonly property int m: 16
    readonly property int l: 24
    readonly property int xl: 32
    readonly property int xxl: 48
}
