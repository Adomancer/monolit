import QtQuick
import qs.services

// Put into a window so the tests can check how its content lies. Does nothing outside of them.
Item {
    id: root
    required property string name
    Component.onCompleted: if (Geometry.on) Geometry.windows = [...Geometry.windows, root]
    Component.onDestruction: if (Geometry.on) Geometry.windows = Geometry.windows.filter(w => w !== root)
}
