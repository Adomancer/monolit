import QtQuick
import qs.components
import qs.services
import qs.theme

// What a note says is private, so the lock screen does not show it.
Widget {
    id: root
    visible: !locked && (sample || !!info.options.text)
    readonly property bool paper: style === "paper"
    title: I18n.t("widget.note")
    color: paper ? Colors.paper : Colors.ground
    quiet: paper ? Colors.ink : Colors.muted
    Label {
        anchors.fill: parent
        text: root.info.options.text || I18n.t("widget.noteHint")
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        font.pixelSize: Fonts.title
        color: root.paper ? Colors.ink : Colors.paper
    }
}
