import QtQuick
import qs.theme

Text {
    property string name
    text: Icons[name] ?? ""
    color: Colors.paper
    renderType: Text.NativeRendering
    font { family: Fonts.icons; pixelSize: Fonts.icon }
    Accessible.ignored: true
}
