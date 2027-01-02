import QtQuick
import qs.components
import qs.services
import qs.surfaces.settings
import qs.theme

// The version that runs, and a button to go to a newer one.
Column {
    id: root
    spacing: Metrics.hair
    readonly property bool released: /^v\d+\.\d+\.\d+$/.test(Updates.newest || Updates.version)

    component Button: Press {
        id: button
        property bool loud: false
        base: loud ? Colors.accent : Colors.ink
        width: visible ? caption.implicitWidth + Metrics.m * 2 : 0
        height: Metrics.module
        radius: Metrics.radiusControl
        opacity: enabled ? 1 : .5
        Label { id: caption; anchors.centerIn: parent; text: button.name; strong: true; color: button.loud ? Colors.accentInk : Colors.paper }
    }
    CardRow {
        width: root.width
        last: !news.visible
        title: I18n.t("updates.version", Updates.version).trim()
        hint: I18n.t(`updates.${Updates.state}`, Updates.newest)
        Button {
            visible: Updates.mine
            name: I18n.t(Updates.available ? "updates.install" : "updates.look")
            loud: Updates.available
            enabled: !Updates.busy
            onClicked: if (Updates.available) Updates.install(); else Updates.look(true)
        }
    }
    CardRow {
        id: news
        visible: root.released
        width: root.width
        first: false
        title: I18n.t("updates.news")
        hint: I18n.t("updates.newsHint")
        Button { name: I18n.t("updates.newsNow"); onClicked: Updates.news() }
    }
}
