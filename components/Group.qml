import QtQuick
import qs.theme

// Rows that belong together. Loose stones need a shape around them; on a slab the slab is enough, unless `solid`.
Stone {
    property bool solid: Metrics.loose
    readonly property int pad: solid ? Metrics.s : 0
    default property alias content: column.data
    color: solid ? Colors.block : "transparent"
    implicitHeight: column.implicitHeight + pad * 2
    Column { id: column; x: parent.pad; y: parent.pad; width: parent.width - parent.pad * 2; spacing: Metrics.loose ? Metrics.xs : Metrics.gap }
}
