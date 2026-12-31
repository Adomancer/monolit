import QtQuick
import qs.components
import qs.services
import qs.theme

Column {
    id: root
    anchors.fill: parent
    spacing: Metrics.gap
    Repeater {
        model: ["lock", "sleep", "logout", "restart", "shutdown"]
        HoldBlock {
            required property string modelData
            width: Metrics.panel
            height: (root.height - Metrics.gap * 4) / 5
            text: I18n.t(`power.${modelData}`)
            hint: I18n.t("power.hold")
            hold: !["lock", "sleep"].includes(modelData)
            onFired: { Panels.close(); Session.run(modelData); }
        }
    }
}
