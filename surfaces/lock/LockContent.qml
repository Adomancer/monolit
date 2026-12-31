import QtQuick
import qs.services
import qs.theme
import qs.widgets

// The wallpaper and the lock layout. Loaded by lock.qml, which keeps working without it.
Item {
    id: root
    required property var session
    Binding { target: Colors; property: "accent"; value: Accent.value }
    Binding { target: Metrics; property: "style"; value: Config.values["style"] }
    Binding { target: Motion; property: "reduced"; value: Config.values["reduceMotion"] }

    Rectangle { anchors.fill: parent; color: Colors.ink }
    Image { anchors.fill: parent; source: Paths.url(Wallpapers.saved); sourceSize: Qt.size(width, height); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    WidgetCanvas {
        anchors.fill: parent
        widgets: Layouts.layout.lock
        locked: true
        session: QtObject {
            readonly property int typed: root.session.typed
            readonly property bool busy: root.session.busy
            readonly property bool failed: root.session.failed
            readonly property string message: root.session.notice || I18n.t(failed ? "lock.wrong" : "lock.type")
        }
    }
}
