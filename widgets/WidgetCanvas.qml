import QtQuick
import Quickshell
import qs.services
import qs.theme
import "../logic/layout.mjs" as Logic

// Lays widgets out on a grid that keeps clear of the bar and the screen edges.
// Shared by the desktop, the editor and the lock screen.
Item {
    id: root
    property var widgets: []
    property bool locked: false
    property bool sample: false
    property var session: null
    property rect covered            // widgets that reach into it hide
    property var live: ({})          // id: rectangle in the area while it is being dragged
    // Cards keep half a gap on each side, so the grid starts that much closer to the edge.
    readonly property int edge: Metrics.desk - Metrics.gap / 2
    readonly property int bar: !locked && Config.values["bar.visible"] ? Metrics.barZone : 0
    readonly property bool low: Config.values["bar.position"] === "bottom"
    readonly property rect area: Qt.rect(edge, edge + (low ? 0 : bar), width - edge * 2, height - edge * 2 - bar)
    readonly property var types: ({
        clock: clockType, date: dateType, lyrics: lyricsType, music: musicType, visualizer: visualizerType, weather: weatherType,
        calendar: calendarType, battery: batteryType, system: systemType, note: noteType, picture: pictureType, password: passwordType
    })

    Component { id: clockType; ClockWidget {} }
    Component { id: dateType; DateWidget {} }
    Component { id: lyricsType; LyricsWidget {} }
    Component { id: musicType; MusicWidget {} }
    Component { id: visualizerType; VisualizerWidget {} }
    Component { id: weatherType; WeatherWidget {} }
    Component { id: calendarType; CalendarWidget {} }
    Component { id: batteryType; BatteryWidget {} }
    Component { id: systemType; SystemWidget {} }
    Component { id: noteType; NoteWidget {} }
    Component { id: pictureType; PictureWidget {} }
    Component { id: passwordType; PasswordWidget {} }

    Repeater {
        // Ids as the model, so editing one widget does not rebuild the others.
        model: ScriptModel { values: root.widgets.map(w => w.id) }
        Loader {
            id: slot
            required property string modelData
            readonly property var info: root.widgets.find(w => w.id === modelData) ?? null
            readonly property var place: info ? root.live[modelData] ?? Logic.rect(info, root.area.width, root.area.height, Metrics.module) : { x: 0, y: 0, w: 1, h: 1 }
            readonly property string type: info?.type ?? ""
            x: root.area.x + place.x + Metrics.gap / 2
            y: root.area.y + place.y + Metrics.gap / 2
            width: place.w - Metrics.gap
            height: place.h - Metrics.gap
            visible: !(x < root.covered.right && x + width > root.covered.left && y < root.covered.bottom && y + height > root.covered.top)
            sourceComponent: root.types[type] ?? null
            onLoaded: {
                item.info = Qt.binding(() => slot.info ?? { style: "", options: {}, anchor: "top-left" });
                item.locked = root.locked;
                item.sample = root.sample;
                if (type === "password") item.session = Qt.binding(() => root.session);
            }
        }
    }
}
