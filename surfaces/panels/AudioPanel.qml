import QtQuick
import qs.components
import qs.services
import qs.theme

Page {
    id: root
    Binding { target: Audio; property: "tracked"; value: [...Audio.streams, ...Audio.devices] }
    Component.onDestruction: Audio.tracked = []

    ValueBlock {
        dominant: true
        interactive: true
        value: Audio.muted ? I18n.t("osd.muted") : `${Audio.percent}`
        label: Audio.deviceName(Audio.sink)
        icon: Audio.icon
        fill: Audio.muted ? 0 : Audio.percent / 100
        over: Audio.percent > 100
        onMoved: f => Audio.setPercent(Math.round(f * 100))
        onStepped: d => Audio.nudge(d)
    }
    Group {
        Heading { text: I18n.t("audio.output") }
        Repeater {
            model: Audio.outputs
            ListRow { required property var modelData; icon: "speaker"; name: Audio.deviceName(modelData); on: modelData === Audio.sink; onClicked: Audio.useOutput(modelData) }
        }
    }
    Group {
        Heading {
            text: I18n.t("audio.input")
            action: Audio.source ? I18n.t(Audio.micMuted ? "osd.muted" : "osd.on") : ""
            onClicked: Audio.toggleMic()
        }
        Repeater {
            model: Audio.inputs
            ListRow { required property var modelData; icon: "microphone"; name: Audio.deviceName(modelData); on: modelData === Audio.source; onClicked: Audio.useInput(modelData) }
        }
    }
    Group {
        Heading { text: I18n.t("audio.apps") }
        Note { visible: Audio.streams.length === 0; text: I18n.t("audio.silent") }
        Repeater {
            model: Audio.streams
            LevelRow {
                required property var modelData
                readonly property var audio: modelData.audio
                name: Audio.appName(modelData)
                value: `${Math.round((audio?.volume ?? 0) * 100)}`
                fill: audio?.volume ?? 0
                muted: audio?.muted ?? false
                onMoved: f => audio.volume = f
                onStepped: d => audio.volume = Math.max(0, Math.min(1, audio.volume + d * 0.05))
            }
        }
    }
}
