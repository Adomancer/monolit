//@ pragma ShellId monolit-proto-huruf
import QtQuick
import Quickshell
import "prototipe/gerak"

// Membandingkan cara menebalkan dan merender huruf raksasa.
ShellRoot {
    FontLoader { source: "aset/font/SofiaSansExtraCondensed.ttf" }
    Jendela {
        anchors { top: true; bottom: true; left: true; right: true }
        color: "#0b0b12"
        Column {
            Repeater {
                model: [[Text.CurveRendering, false], [Text.CurveRendering, true], [Text.QtRendering, true], [Text.NativeRendering, true]]
                Text {
                    required property var modelData
                    text: "KITA 62 " + ["Qt", "Native", "Curve"][modelData[0]] + (modelData[1] ? " sumbu" : " weight")
                    color: "#f4f1f3"; renderType: modelData[0]
                    font { family: "Sofia Sans Extra Condensed"; pixelSize: 210; weight: Font.Black; variableAxes: modelData[1] ? { "wght": 900 } : {} }
                }
            }
        }
    }
}
