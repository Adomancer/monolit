import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/time.mjs" as Time

// Visible only while recording. Click to stop.
BarButton {
    id: root
    property int seconds: 0
    readonly property bool present: Capture.recording
    name: I18n.t("capture.stop")
    base: Colors.danger
    tall: Metrics.loose
    inset: Metrics.loose ? Metrics.m : Metrics.cellPad
    onClicked: Capture.stop()
    Timer { interval: 1000; repeat: true; running: root.present; triggeredOnStart: true; onTriggered: root.seconds = (Date.now() - Capture.since) / 1000 }
    Icon { anchors.verticalCenter: parent.verticalCenter; name: "record"; color: Colors.ink }
    Label { anchors.verticalCenter: parent.verticalCenter; text: Time.clock(root.seconds); strong: true; color: Colors.ink }
}
