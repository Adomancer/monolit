import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../logic/overview.mjs" as Logic

// One workspace: the small desktop while it is open, and the base with its number.
Item {
    id: root
    required property var view
    required property int number
    required property int place
    readonly property bool opened: view.open === number
    readonly property var spot: Logic.pillar(view.plan, Metrics.gap, place, view.openIndex)
    property real spread: opened ? 1 : 0    // 0 piled up, 1 laid out as on the screen
    readonly property bool settled: view.back === 1
    // In the last moment the open one is the screen itself.
    readonly property var stage: Logic.between(opened ? view.whole : Logic.stage(view.plan, x, width), Logic.stage(view.plan, x, width), view.back)
    readonly property var pile: view.piles[number] ?? []
    readonly property bool aimed: view.aim === place && !opened
    Behavior on spread { enabled: root.view.begun; Move { duration: Motion.stretch } }
    Behavior on x { enabled: root.settled; Move { duration: Motion.stretch } }
    Behavior on width { enabled: root.settled; Move { duration: Motion.stretch } }
    x: spot.x
    width: spot.w
    height: parent.height

    // The picture of the desktop, from the cache of the real one.
    readonly property int corner: Math.round(Metrics.radiusSlab * .75)
    ClippingRectangle {
        visible: root.spread > 0
        x: root.stage.x - root.x
        y: root.stage.y
        width: root.stage.w
        height: root.stage.h
        opacity: root.spread
        radius: root.corner * root.view.back
        color: Colors.ink
        Image {
            anchors.fill: parent
            source: root.spread > 0 ? Paths.url(Wallpapers.shown) : ""
            sourceSize: Qt.size(root.view.width * root.view.devicePixelRatio, root.view.height * root.view.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
    Press {
        id: base
        name: I18n.t("overview.workspace", root.number)
        activeFocusOnTab: false
        width: parent.width
        height: Metrics.block
        // Comes up from below while the screen steps back.
        y: root.view.plan.floor + Metrics.gap + (1 - root.view.back) * (height + Metrics.xl)
        radius: Metrics.radius
        base: root.opened ? Colors.accent : root.aimed ? Colors.paper : Colors.ground
        readonly property color ink: root.opened ? Colors.accentInk : root.aimed ? Colors.ink : root.pile.length ? Colors.paper : Colors.muted
        onClicked: root.view.enter(root.number, "")
        GiantText {
            id: digit
            x: Math.round(Math.min(Metrics.l, root.view.plan.column * .2))
            y: Metrics.l
            width: root.view.plan.column - x * 2
            height: parent.height - y * 2
            alignX: .5
            alignY: .5
            text: `${root.number}`
            color: base.ink
        }
        Item {
            anchors { left: digit.right; leftMargin: Metrics.l; right: parent.right; rightMargin: Metrics.inset; top: parent.top; bottom: parent.bottom }
            visible: root.opened && width > Metrics.module * 4
            opacity: root.spread
            Column {
                anchors { left: parent.left; right: hint.left; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter }
                spacing: Metrics.xs
                Display { width: parent.width; font.pixelSize: Fonts.heading; elide: Text.ElideRight; textFormat: Text.PlainText; color: base.ink; text: root.view.current ? Workspaces.nameOf(root.view.current.t) : I18n.t("overview.empty") }
                Label { width: parent.width; visible: text; elide: Text.ElideRight; textFormat: Text.PlainText; color: base.ink; text: root.view.current?.t.title ?? "" }
            }
            Label { id: hint; anchors { right: parent.right; verticalCenter: parent.verticalCenter } color: base.ink; text: root.view.width > Metrics.module * 30 ? I18n.t(root.pile.length ? "overview.hint" : "overview.hintEmpty") : "" }
        }
    }
}
