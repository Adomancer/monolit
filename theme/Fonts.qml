pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property string ownText                 // chosen in the config instead of the bundled ones
    property string ownDisplay
    readonly property string text: ownText || sans.name
    readonly property string display: ownDisplay || condensed.name
    readonly property string icons: phosphor.name
    readonly property string openIcons: phosphorOpen.name
    // Variable fonts from a FontLoader ignore font.weight, so weight goes through the axis.
    readonly property var black: ({ "wght": 900 })
    readonly property var medium: ({ "wght": 500 })
    readonly property var bold: ({ "wght": 700 })

    // Other fonts take their weight the usual way.
    readonly property int displayWeight: ownDisplay ? Font.Black : Font.Normal
    function textWeight(strong: bool): int { return !ownText ? Font.Normal : strong ? Font.Bold : Font.Medium; }
    function installed(family: string): bool { return Qt.fontFamilies().includes(family); }

    readonly property int small: Metrics.px(14)
    readonly property int body: Metrics.px(17)
    readonly property int icon: Metrics.px(24)
    readonly property int bar: Metrics.inBar(Metrics.pick(22, 26, 22))
    readonly property int clock: Metrics.inBar(Metrics.pick(32, 38, 32))
    readonly property int title: Metrics.px(22)
    readonly property int large: Metrics.px(32)
    readonly property int heading: Metrics.px(46)
    readonly property int hero: Metrics.px(92)
    readonly property int huge: Metrics.px(140)

    readonly property int poster: Metrics.px(420)
    readonly property real tight: .86    // line height of stacked capitals

    FontLoader { id: sans; source: "../assets/fonts/SofiaSans.ttf" }
    FontLoader { id: condensed; source: "../assets/fonts/SofiaSansExtraCondensed.ttf" }
    FontLoader { id: phosphor; source: "../assets/fonts/Phosphor-Fill.ttf" }
    FontLoader { id: phosphorOpen; source: "../assets/fonts/Phosphor.ttf" }
}
