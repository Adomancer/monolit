import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// A tray app's own menu, drawn as rows. Submenus open in place.
Page {
    id: root
    property var trail: []       // opened submenus, outermost first
    readonly property var app: Panels.trayItem
    onAppChanged: trail = []

    QsMenuOpener { id: opener; menu: root.trail.length ? root.trail[root.trail.length - 1] : root.app?.menu ?? null }
    Group {
        Heading { text: root.app?.tooltipTitle || root.app?.title || root.app?.id || "" }
        ListRow { visible: root.trail.length > 0; icon: "caretLeft"; name: root.trail[root.trail.length - 1]?.text ?? ""; onClicked: root.trail = root.trail.slice(0, -1) }
        Repeater {
            model: opener.children
            Loader {
                id: entry
                required property QsMenuEntry modelData
                sourceComponent: modelData.isSeparator ? space : row
                Component { id: space; Item { width: Metrics.inner; height: Metrics.s } }
                Component {
                    id: row
                    ListRow {
                        enabled: entry.modelData.enabled
                        opacity: enabled ? 1 : .5
                        name: entry.modelData.text
                        on: entry.modelData.buttonType !== QsMenuButtonType.None && entry.modelData.checkState === Qt.Checked
                        icon: on ? "check" : ""
                        detail: entry.modelData.hasChildren ? "›" : ""
                        onClicked: {
                            if (entry.modelData.hasChildren) { root.trail = [...root.trail, entry.modelData]; return; }
                            entry.modelData.triggered();
                            Panels.close();
                        }
                    }
                }
            }
        }
    }
}
