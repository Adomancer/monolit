pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string text: sans.name
    readonly property string display: condensed.name
    readonly property string icons: phosphor.name
    readonly property string openIcons: phosphorOpen.name
    // Variable fonts from a FontLoader ignore font.weight, so weight goes through the axis.
    readonly property var black: ({ "wght": 900 })
    readonly property var medium: ({ "wght": 500 })
    readonly property var bold: ({ "wght": 700 })

    readonly property int small: 14
    readonly property int body: 17
    readonly property int icon: 24
    readonly property int bar: Metrics.pick(22, 26, 22)
    readonly property int clock: Metrics.pick(32, 38, 32)
    readonly property int title: 22
    readonly property int large: 32
    readonly property int heading: 46
    readonly property int hero: 92
    readonly property int huge: 140

    readonly property int poster: 420
    readonly property real tight: .86    // line height of stacked capitals

    FontLoader { id: sans; source: "../assets/fonts/SofiaSans.ttf" }
    FontLoader { id: condensed; source: "../assets/fonts/SofiaSansExtraCondensed.ttf" }
    FontLoader { id: phosphor; source: "../assets/fonts/Phosphor-Fill.ttf" }
    FontLoader { id: phosphorOpen; source: "../assets/fonts/Phosphor.ttf" }
}
