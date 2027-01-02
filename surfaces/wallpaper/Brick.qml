import QtQuick
import QtQuick.Window
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// One picture in the wall. Only those on the screen and close to it exist.
Loader {
    id: root
    required property int index
    required property var view
    readonly property string path: view.order[index] ?? ""
    readonly property var spot: view.laid.spots[index] ?? { x: 0, y: 0, w: 0, h: 0 }
    readonly property bool chosen: index === view.index
    readonly property bool sharp: item?.sharp ?? false
    active: path && spot.x + spot.w > -view.width / 2 && spot.x < view.width * 1.5
    z: chosen ? 2 : item && item.height > view.wall.h ? 1 : 0

    sourceComponent: Item {
        id: brick
        readonly property bool sharp: full.status === Image.Ready
        x: root.spot.x
        y: root.spot.y
        width: root.spot.w
        height: root.spot.h
        Behavior on x { enabled: root.view.touched; Move { duration: Motion.line } }
        Behavior on y { enabled: root.view.touched; Move { duration: Motion.line } }
        Behavior on width { enabled: root.view.touched; Move { duration: Motion.line } }
        Behavior on height { enabled: root.view.touched; Move { duration: Motion.line } }
        Accessible.role: Accessible.ListItem
        Accessible.name: root.path.replace(/^.*\//, "")

        ClippingRectangle {
            id: shape
            anchors.fill: parent
            radius: Metrics.radius * (root.view.zoom && root.chosen ? root.view.back : 1)
            color: Colors.inkRaised
            Image {
                anchors.fill: parent
                source: Paths.url(root.path)
                sourceSize: Qt.size(root.view.wall.h * 1.8 * root.view.devicePixelRatio, root.view.wall.h * root.view.devicePixelRatio)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { Move {} }
            }
            // The very picture of the desktop, so it is loaded once for both.
            Image {
                id: full
                anchors.fill: parent
                source: root.chosen && Wallpapers.shown === root.path ? Paths.url(root.path) : ""
                sourceSize: Qt.size(root.view.width * root.view.devicePixelRatio, root.view.height * root.view.devicePixelRatio)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Rectangle { anchors.fill: parent; color: Colors.ink; opacity: root.chosen || hover.hovered ? 0 : .12; Behavior on opacity { Move {} } }
        }
        Rectangle {
            anchors { fill: parent; margins: -Metrics.ring }
            visible: root.chosen
            opacity: root.view.zoom ? root.view.back : 1
            radius: shape.radius + Metrics.ring
            color: "transparent"
            border { width: Metrics.ring; color: Colors.accent }
        }
        Rectangle {
            visible: root.chosen && brick.width > width + Metrics.l
            opacity: root.view.back
            anchors { left: parent.left; bottom: parent.bottom; margins: Metrics.snug }
            width: words.width + Metrics.m * 2
            height: Metrics.module
            radius: Metrics.pill(height)
            color: Colors.ground
            Row {
                id: words
                anchors.centerIn: parent
                spacing: Metrics.snug
                Label { text: `${root.index + 1} / ${root.view.order.length}`; strong: true }
                Label { text: I18n.t("wallpaper.hint"); color: Colors.muted }
            }
        }
        HoverHandler { id: hover }
        TapHandler { onTapped: if (root.chosen) root.view.keep(); else root.view.choose(root.index) }
    }
}
