import QtQuick
import qs.components
import qs.services
import qs.theme
import "../logic/weather.mjs" as Sky

Widget {
    id: root
    readonly property var now: Weather.now ?? (sample ? { temperature: 27, code: 2 } : null)
    readonly property var sky: Sky.describe(now?.code ?? 0)
    readonly property bool block: style === "block"
    readonly property color ink: block ? Colors.paper : text
    visible: !!now
    Timer { interval: 31 * 60000; repeat: true; running: !root.sample; triggeredOnStart: true; onTriggered: Weather.refresh() }
    Rectangle { anchors.fill: parent; visible: root.block; color: Colors.ink }
    GiantText { id: degrees; anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: root.block ? Metrics.l : 0 } width: parent.width * .55; text: `${root.now?.temperature ?? ""}°`; color: root.ink; alignY: .5 }
    Column {
        anchors { left: degrees.left; leftMargin: degrees.drawnWidth + Metrics.l; right: parent.right; verticalCenter: parent.verticalCenter }
        Icon { name: root.sky.icon; color: root.ink; font.pixelSize: Fonts.heading }
        Label { width: parent.width; text: I18n.t(root.sky.text); color: root.ink; wrapMode: Text.Wrap; strong: !root.block }
    }
}
