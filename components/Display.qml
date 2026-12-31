import QtQuick
import qs.theme

// Heavy condensed capitals. NativeRendering keeps large diagonals smooth.
Text {
    color: Colors.paper
    renderType: Text.NativeRendering
    font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: Fonts.title; capitalization: Font.AllUppercase }
}
