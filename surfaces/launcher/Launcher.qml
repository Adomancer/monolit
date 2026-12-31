import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/search.mjs" as Search
import "../../logic/calc.mjs" as Calc

Item {
    id: root
    anchors.fill: parent
    readonly property string query: field.text
    function takeFocus(): void { field.focusInput(); }

    function panel(id: string, name: string, icon: string): var { return { kind: "action", id: `panel.${id}`, name: I18n.t(name), icon, run: () => Panels.open(id) }; }
    function action(id: string, name: string, icon: string, run: var): var { return { kind: "action", id: `action.${id}`, name: I18n.t(name), icon, run: () => { Panels.close(); run(); } }; }
    readonly property var actions: [
        panel("wallpaper", "action.wallpaper", "image"), panel("clipboard", "action.clipboard", "clipboard"), panel("system", "action.system", "speaker"),
        panel("network", "network.wifi", "wifiHigh"), panel("network", "network.bluetooth", "bluetooth"), panel("today", "action.today", "calendar"), panel("music", "action.music", "music"), panel("power", "action.power", "power"),
        action("lock", "power.lock", "lock", () => Session.run("lock")), action("sleep", "power.sleep", "moon", () => Session.run("sleep")),
        action("random", "action.randomWallpaper", "shuffle", () => Wallpapers.random()), action("night", "system.night", "moon", () => NightLight.on = !NightLight.on),
        action("dnd", "system.dnd", "bellSlash", () => Config.set("notifications.dnd", !Notifs.silent)), action("awake", "system.awake", "coffee", () => Awake.on = !Awake.on),
        action("editor", "action.editor", "layout", () => Editor.open("desktop")), action("lockEditor", "action.lockEditor", "layout", () => Editor.open("lock")),
        action("settings", "action.settings", "gear", () => Settings.active = true), action("picture", "action.picture", "camera", () => Capture.choose("picture")),
        action("text", "action.text", "textScan", () => Capture.choose("text")), action("record", "action.record", "record", () => Capture.choose("record")),
        action("bar", "action.bar", "eyeSlash", () => Config.set("bar.visible", !Config.values["bar.visible"]))
    ].map(a => Object.assign(a, { detail: I18n.t("launcher.action") }))

    readonly property var results: {
        const q = query;
        if (q.startsWith(">")) return Search.rank(q.slice(1), actions, Apps.uses, 40);
        const sum = Calc.calculate(q);
        const found = Search.rank(q, q.trim() ? [...Apps.list, ...actions] : Apps.list, Apps.uses, 40);
        return sum === null ? found : [{ kind: "sum", id: "sum", name: `${sum}`, detail: I18n.t("launcher.copy"), icon: "calculator" }, ...found];
    }
    onResultsChanged: { list.currentIndex = 0; list.positionViewAtBeginning(); }

    function pick(item: var): void {
        if (!item) return;
        if (item.kind === "app") { Panels.close(); Apps.launch(item.entry); }
        else if (item.kind === "sum") { Panels.close(); Clipboard.copyText(item.name); }
        else { Apps.count(item.id); item.run(); }
    }
    Keys.onDownPressed: list.incrementCurrentIndex()
    Keys.onUpPressed: list.decrementCurrentIndex()
    Keys.onTabPressed: list.incrementCurrentIndex()
    Keys.onBacktabPressed: list.decrementCurrentIndex()

    Field { id: field; icon: "search"; placeholder: I18n.t("launcher.search"); onAccepted: root.pick(root.results[list.currentIndex]); onCancelled: Panels.close() }
    Note { anchors.top: field.bottom; visible: root.results.length === 0; text: I18n.t("launcher.none") }
    ListView {
        id: list
        anchors { top: field.bottom; topMargin: Metrics.gap; bottom: parent.bottom; left: parent.left; right: parent.right }
        spacing: Metrics.gap
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        model: root.results
        delegate: ResultRow { onPicked: root.pick(modelData); onPointed: list.currentIndex = index }
    }
}
