import QtQuick
import qs.components
import qs.services
import qs.theme

Column {
    id: root
    anchors { fill: parent; topMargin: Metrics.loose ? Metrics.gap : 0; bottomMargin: anchors.topMargin }
    spacing: Metrics.gap
    Repeater {
        model: ["lock", "sleep", "logout", "restart", "shutdown"]
        HoldBlock {
            required property string modelData
            width: Metrics.column
            // The first one is the dominant stone, twice as tall as the others.
            required property int index
            dominant: index === 0 && Metrics.loose
            height: !Metrics.loose ? Metrics.tile : (root.height - Metrics.gap * 4) / 6 * (dominant ? 2 : 1)
            text: I18n.t(`power.${modelData}`)
            hint: I18n.t("power.hold")
            hold: !["lock", "sleep"].includes(modelData)
            onFired: { Panels.close(); Session.run(modelData); }
        }
    }
}
