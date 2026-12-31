import QtQuick
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    readonly property int percent: Power.hasBattery ? Power.percent : 84
    visible: sample || Power.hasBattery
    title: I18n.t("widget.battery")
    glyph: Power.icon
    Display { id: number; anchors { left: parent.left; bottom: parent.bottom } text: root.percent; font.pixelSize: Fonts.heading; height: Fonts.heading; verticalAlignment: Text.AlignVCenter }
    Track { anchors { left: number.right; leftMargin: Metrics.m; right: parent.right; verticalCenter: number.verticalCenter } height: Metrics.m; radius: Metrics.pill(height); color: Colors.inkRaised; fill: root.percent / 100; fillColor: Power.low ? Colors.danger : Colors.paper }
}
