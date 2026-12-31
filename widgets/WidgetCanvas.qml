import QtQuick
import Quickshell
import qs.services
import qs.theme
import "../logic/layout.mjs" as Logic
import "../logic/ground.mjs" as Ground

// Lays widgets out on the grid. Shared by the desktop, the editor and the lock screen.
Item {
    id: root
    property var widgets: []
    property bool locked: false
    property bool sample: false
    property var session: null
    property rect covered            // widgets that reach into it hide
    property var live: ({})          // id: rectangle in pixels while it is being dragged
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
            readonly property var place: info ? root.live[modelData] ?? Logic.rect(info, root.width, root.height) : { x: 0, y: 0, w: 1, h: 1 }
            readonly property string type: info?.type ?? ""
            // Blocks keep the gap between each other and the margin to the screen edge.
            readonly property bool stone: Ground.ON_BLOCK.includes(info?.style ?? "")
            function trim(edge: bool): real { return !stone ? 0 : edge ? Math.max(Metrics.gap, Metrics.margin) : Metrics.gap / 2; }
            readonly property real before: trim(place.x <= 0)
            readonly property real above: trim(place.y <= 0)
            x: place.x + before
            y: place.y + above
            width: place.w - before - trim(place.x + place.w >= root.width)
            height: place.h - above - trim(place.y + place.h >= root.height)
            visible: !(place.x < root.covered.right && place.x + place.w > root.covered.left && place.y < root.covered.bottom && place.y + place.h > root.covered.top)
            sourceComponent: root.types[type] ?? null
            // Text without a block behind it takes black or white from the wallpaper.
            Loader {
                id: ground
                active: root.width > 0 && root.height > 0 && !!slot.info && !!Wallpapers.size && !Ground.ON_BLOCK.includes(slot.info.style)
                sourceComponent: GroundSample { spot: Ground.onPicture(Logic.rect(slot.info, root.width, root.height), root.width, root.height, Wallpapers.size) }
            }
            onLoaded: {
                item.info = Qt.binding(() => slot.info ?? { style: "", options: {}, anchor: "top-left" });
                item.bright = Qt.binding(() => ground.item?.bright ?? false);
                item.locked = root.locked;
                item.sample = root.sample;
                if (type === "password") item.session = Qt.binding(() => root.session);
            }
        }
    }
}
