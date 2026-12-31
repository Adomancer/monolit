import QtQuick
import qs.theme

// Filled, to hold its own beside the heavy type.
Text {
    property string name
    readonly property bool open: Icons.open.includes(name)
    text: Icons[name] ?? ""
    color: Colors.paper
    style: open ? Text.Outline : Text.Normal
    styleColor: color
    renderType: Text.NativeRendering
    font { family: open ? Fonts.openIcons : Fonts.icons; pixelSize: Fonts.icon }
    Accessible.ignored: true
}
