import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// A row of pictures. Moving through it previews on the real desktop.
Item {
    id: root
    anchors.fill: parent
    property bool kept: false
    function takeFocus(): void { list.forceActiveFocus(); }
    function keep(i: int): void { kept = true; Wallpapers.save(Wallpapers.at(i)); Panels.close(); }
    function start(): void {
        if (!Wallpapers.ready) return;
        list.currentIndex = Math.max(0, Wallpapers.indexOf(Wallpapers.saved));
        list.positionViewAtIndex(list.currentIndex, ListView.Center);
    }
    Component.onCompleted: start()
    Component.onDestruction: if (!kept) Wallpapers.preview = ""
    Connections { target: Wallpapers; function onReadyChanged(): void { root.start(); } }
    Connections { target: Panels; function onActiveChanged(): void { if (Panels.active !== "wallpaper" && !root.kept) { settle.stop(); Wallpapers.preview = ""; } } }
    // Holding an arrow key should not load every picture on the way.
    Timer { id: settle; interval: Motion.settle; onTriggered: Wallpapers.preview = Wallpapers.at(list.currentIndex) }

    Item {
        id: head
        width: parent.width
        height: Metrics.row
        Display { anchors { left: parent.left; leftMargin: Metrics.rowInset; right: hint.left; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } font.pixelSize: Fonts.heading; elide: Text.ElideRight; textFormat: Text.PlainText
            text: Wallpapers.count ? Wallpapers.at(list.currentIndex).replace(/^.*\//, "").replace(/\.\w+$/, "").replace(/[_-]+/g, " ") : I18n.t("wallpaper.none", Wallpapers.folder) }
        Label { id: hint; anchors { right: count.left; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: I18n.t("wallpaper.hint"); color: Colors.muted }
        Label { id: count; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } text: `${list.currentIndex + 1} / ${Wallpapers.count}`; strong: true }
    }
    ClippingRectangle {
        anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom; topMargin: Metrics.s }
        radius: Metrics.inside(Metrics.radiusSlab, Metrics.loose ? Metrics.s : Metrics.pad)
        color: "transparent"
        ListView {
            id: list
            anchors.fill: parent
            orientation: ListView.Horizontal
            spacing: Metrics.gap
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: Motion.page
            preferredHighlightBegin: (width - Metrics.block * 2) / 2
            preferredHighlightEnd: preferredHighlightBegin + Metrics.block * 2
            highlightRangeMode: ListView.ApplyRange
            reuseItems: true
            model: Wallpapers.count
            property bool touched: false
            onCurrentIndexChanged: if (touched) settle.restart()
            Keys.onLeftPressed: { touched = true; decrementCurrentIndex(); }
            Keys.onRightPressed: { touched = true; incrementCurrentIndex(); }
            Keys.onReturnPressed: root.keep(currentIndex)
            Keys.onEnterPressed: root.keep(currentIndex)
            delegate: Item {
                id: cell
                required property int index
                readonly property bool current: ListView.isCurrentItem
                width: Metrics.block * 2
                height: list.height
                ClippingRectangle {
                    anchors.fill: parent
                    radius: Metrics.inside(Metrics.radiusSlab, Metrics.loose ? Metrics.s : Metrics.pad)
                    color: Colors.inkRaised
                    Image { anchors.fill: parent; source: Paths.url(Wallpapers.at(cell.index)); sourceSize: Qt.size(width, height); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                Stone { visible: cell.current; x: Metrics.s; anchors { bottom: parent.bottom; bottomMargin: Metrics.s } width: parent.width - Metrics.s * 2; height: Metrics.m; color: Colors.accent }
                TapHandler {
                    // First click previews, a click on the current one keeps it.
                    onTapped: if (cell.current && list.touched) root.keep(cell.index); else { list.touched = true; list.currentIndex = cell.index; settle.restart(); }
                }
            }
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                property real rest: 0
                onWheel: event => {
                    rest -= (event.angleDelta.y || event.angleDelta.x) / 120;
                    const whole = Math.trunc(rest);
                    if (whole) { rest -= whole; list.touched = true; list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + whole)); }
                }
            }
        }
    }
}
