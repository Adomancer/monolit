import QtQuick
import qs.components
import qs.services
import qs.theme

// Today's date, giant. As stones it is an accent block and a paper block; on a slab the words
// stand beside the number, together exactly as tall as it is.
Loader {
    id: root
    property date date
    sourceComponent: Metrics.loose ? stones : slab

    component Word: GiantText { alignY: .5 }
    Component {
        id: stones
        Row {
            spacing: Metrics.gap
            Stone {
                width: Metrics.twoThirds
                height: Metrics.stone
                color: Colors.accent
                Word { anchors { fill: parent; margins: Metrics.xl } text: `${root.date.getDate()}`; measure: "00"; color: Colors.accentInk; alignX: .5 }
            }
            Stone {
                width: Metrics.third
                height: Metrics.stone
                color: Colors.paper
                Column {
                    anchors { fill: parent; margins: Metrics.l; topMargin: Metrics.xl; bottomMargin: Metrics.xl }
                    spacing: Metrics.l
                    component Short: Word { width: parent.width; height: (parent.height - Metrics.l) / 2; color: Colors.ink; alignX: .5 }
                    Short { text: I18n.locale.dayName(root.date.getDay(), Locale.ShortFormat).slice(0, 3) }
                    Short { text: I18n.locale.monthName(root.date.getMonth(), Locale.ShortFormat).slice(0, 3) }
                }
            }
        }
    }
    Component {
        id: slab
        Stone {
            height: Metrics.block
            color: Metrics.fused ? Colors.block : "transparent"
            GiantText { id: number; x: Metrics.inset; y: Metrics.l; width: parent.width / 2; height: parent.height - Metrics.l * 2; text: `${root.date.getDate()}`; color: Colors.accent }
            Column {
                anchors { left: number.left; leftMargin: number.drawnWidth + Metrics.inset; right: parent.right; rightMargin: Metrics.inset; top: number.top }
                spacing: Metrics.m
                component Long: GiantText { width: parent.width; height: (number.height - Metrics.m) / 2 }
                Long { text: I18n.locale.dayName(root.date.getDay()) }
                Long { text: I18n.locale.monthName(root.date.getMonth()); color: Metrics.fused ? Colors.muted : Colors.paper }
            }
        }
    }
}
