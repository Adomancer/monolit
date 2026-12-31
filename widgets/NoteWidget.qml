import QtQuick
import qs.components
import qs.services
import qs.theme

// What a note says is private, so the lock screen does not show it.
Widget {
    id: root
    visible: !locked && (sample || !!info.options.text)
    readonly property bool paper: style === "paper"
    Rectangle { anchors.fill: parent; color: root.paper ? Colors.paper : Colors.ink }
    Label {
        anchors { fill: parent; margins: Metrics.l }
        text: root.info.options.text || I18n.t("widget.noteHint")
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        font.pixelSize: Fonts.title
        color: root.paper ? Colors.ink : Colors.paper
    }
}
