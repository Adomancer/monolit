import QtQuick
Column {
    x: 24; y: 24; spacing: 12
    Text { text: "FIREFOX"; color: "#f4f1f3"; font { family: "Sofia Sans Extra Condensed"; variableAxes: ({ "wght": 900 }); pixelSize: 140 } renderType: Text.NativeRendering }
    Repeater {
        model: ["Files", "Kitty", "Spotify", "Zed", "Gimp", "Kalkulator"]
        Text { required property string modelData; text: modelData; color: "#8d8a9b"; font { family: "Sofia Sans"; pixelSize: 22; weight: Font.Medium } }
    }
}
