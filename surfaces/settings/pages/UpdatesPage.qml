import QtQuick
import qs.components
import qs.services
import qs.theme

// The version that runs, large, and a button to go to a newer one.
Row {
    id: root
    spacing: Metrics.s
    readonly property int high: Metrics.module * 8
    readonly property string release: Updates.newest || Updates.version
    readonly property bool released: /^v\d+\.\d+\.\d+$/.test(release)
    // A version between two releases has a tail that says nothing here.
    readonly property string large: (/^v[\d.]+/.exec(Updates.available ? Updates.newest : Updates.version) ?? ["Monolit"])[0]

    component Act: Press {
        id: act
        property color ink: Colors.paper
        width: caption.implicitWidth + Metrics.l * 2
        height: Metrics.row
        radius: Metrics.inside(Metrics.radiusCard, Metrics.s)
        opacity: enabled ? 1 : .5
        anchors { right: parent.right; bottom: parent.bottom; margins: Metrics.m }
        Label { id: caption; anchors.centerIn: parent; text: act.name; strong: true; color: act.ink }
    }
    Stone {
        id: main
        readonly property color ink: Updates.available ? Colors.accentInk : Colors.paper
        width: root.released ? root.width - news.width - Metrics.s : root.width
        height: root.high
        radius: Metrics.radiusCard
        color: Updates.available ? Colors.accent : Colors.inkRaised
        Mark { x: Metrics.l; y: Metrics.l; height: Metrics.xxl; color: main.ink; stone: Updates.available ? Colors.paper : Colors.accent }
        Display { anchors { left: parent.left; leftMargin: Metrics.l; bottom: words.top } text: root.large; font.pixelSize: Fonts.huge; color: main.ink }
        Label {
            id: words
            anchors { left: parent.left; leftMargin: Metrics.l; right: act.visible ? act.left : parent.right; rightMargin: Metrics.m; bottom: parent.bottom; bottomMargin: Metrics.l }
            text: I18n.t(`updates.${Updates.state}`, Updates.newest)
            wrapMode: Text.Wrap
            color: main.ink
        }
        Act {
            id: act
            visible: Updates.mine
            name: I18n.t(Updates.available ? "updates.install" : "updates.look")
            base: Updates.available ? Colors.ink : Colors.paper
            ink: Updates.available ? Colors.paper : Colors.ink
            enabled: !Updates.busy
            onClicked: if (Updates.available) Updates.install(); else Updates.look(true)
        }
    }
    Press {
        id: news
        visible: root.released
        width: Metrics.module * 7
        height: root.high
        radius: Metrics.radiusCard
        base: Colors.inkRaised
        name: I18n.t("updates.news")
        onClicked: Updates.news()
        Icon { anchors { right: parent.right; top: parent.top; margins: Metrics.l } name: "arrowRight" }
        Column {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.l }
            spacing: Metrics.xs
            Display { width: parent.width; text: news.name; font.pixelSize: Fonts.heading; wrapMode: Text.Wrap }
            Label { width: parent.width; text: I18n.t("updates.newsHint"); wrapMode: Text.Wrap; color: Colors.muted }
        }
    }
}
