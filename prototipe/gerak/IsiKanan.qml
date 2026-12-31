import QtQuick
Column {
    width: 480; spacing: 2
    Repeater {
        model: [["62", 0.62], ["85", 0.85]]
        Rectangle {
            id: baris
            required property var modelData
            width: 480; height: 150; color: "#181823"
            Rectangle { width: parent.width * baris.modelData[1]; height: 150; color: "#f4f1f3" }
            Text { x: 24; y: 8; text: baris.modelData[0]; color: "#0b0b12"; font { family: "Sofia Sans Extra Condensed"; variableAxes: ({ "wght": 900 }); pixelSize: 140 } renderType: Text.NativeRendering }
        }
    }
}
