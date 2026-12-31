import QtQuick
import qs.components
import qs.services
import qs.theme
import "../logic/weather.mjs" as Sky

Widget {
    id: root
    readonly property var now: Weather.now ?? (sample ? { temperature: 27, code: 2 } : null)
    readonly property var sky: Sky.describe(now?.code ?? 0)
    visible: !!now
    title: Weather.shownPlace || I18n.t("widget.weather")
    // After a failure, such as wifi that is not up yet at login, it asks again soon.
    Timer { interval: Weather.problem === "offline" ? 60000 : 31 * 60000; repeat: true; running: !root.sample; triggeredOnStart: true; onTriggered: Weather.refresh() }
    Row {
        id: line
        anchors.top: parent.top
        height: parent.height - (says.visible ? says.height : 0)
        spacing: Metrics.snug
        Icon { anchors.verticalCenter: parent.verticalCenter; name: root.sky.icon; font.pixelSize: Fonts.heading }
        Display { anchors.verticalCenter: parent.verticalCenter; text: `${root.now?.temperature ?? ""}°`; font.pixelSize: Fonts.heading }
    }
    Label { id: says; visible: parent.height >= Fonts.heading + Metrics.l; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } text: I18n.t(root.sky.text); elide: Text.ElideRight }
}
