import QtQuick
import qs.theme

Text {
    property bool strong: false
    color: Colors.paper
    renderType: Text.NativeRendering
    font { family: Fonts.text; variableAxes: strong ? Fonts.bold : Fonts.medium; weight: Fonts.textWeight(strong); pixelSize: Fonts.body }
}
