import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme
import "../../logic/search.mjs" as Search
import "../../logic/calc.mjs" as Calc

Item {
    id: root
    anchors.fill: parent
    readonly property string query: field.text
    property int current: 0
    function takeFocus(): void { field.focusInput(); }

    function panel(id: string, name: string, icon: string): var { return { kind: "action", id: `panel.${id}`, name: I18n.t(name), icon, run: () => Panels.open(id) }; }
    function action(id: string, name: string, icon: string, run: var): var { return { kind: "action", id: `action.${id}`, name: I18n.t(name), icon, run: () => { Panels.close(); run(); } }; }
    readonly property var actions: [
        panel("wallpaper", "action.wallpaper", "image"), panel("clipboard", "action.clipboard", "clipboard"), panel("system", "action.system", "speaker"),
        panel("network", "network.wifi", "wifiHigh"), panel("network", "network.bluetooth", "bluetooth"), panel("today", "action.today", "calendar"), panel("music", "action.music", "music"), panel("power", "action.power", "power"), panel("keys", "key.keys", "keyboard"), panel("wellbeing", "settings.wellbeing", "hourglass"),
        action("lock", "power.lock", "lock", () => Session.run("lock")), action("sleep", "power.sleep", "moon", () => Session.run("sleep")),
        action("random", "action.randomWallpaper", "shuffle", () => Wallpapers.random()), action("night", "system.night", "moon", () => NightLight.toggle()),
        action("dnd", "system.dnd", "bellSlash", () => Config.set("notifications.dnd", !Notifs.silent)), action("awake", "system.awake", "coffee", () => Awake.on = !Awake.on),
        action("editor", "action.editor", "layout", () => Editor.open("desktop")), action("lockEditor", "action.lockEditor", "layout", () => Editor.open("lock")),
        action("settings", "action.settings", "gear", () => Settings.active = true), action("picture", "action.picture", "camera", () => Capture.choose("picture")),
        action("edit", "action.edit", "camera", () => Capture.choose("edit")),
        action("text", "action.text", "textScan", () => Capture.choose("text")), action("record", "action.record", "record", () => Capture.choose("record")),
        panel("overview", "key.overview", "layout"),
        action("mode", "action.mode", "palette", () => Config.set("look.mode", Accent.light ? "dark" : "light")),
        action("style", "action.style", "layout", () => Styles.next()),
        action("bar", "action.bar", "eyeSlash", () => Config.set("bar.visible", !Config.values["bar.visible"]))
    ].map(a => Object.assign(a, { detail: I18n.t("launcher.action") }))

    readonly property var uses: Config.values["launcher.learn"] ? Apps.uses : ({})
    readonly property var engine: Search.ENGINES[Config.values["launcher.web"]] ?? null
    readonly property var results: {
        const q = query, uses = root.uses;
        if (q.startsWith(">")) return Search.rank(q.slice(1), actions, uses, 40);
        const sum = Calc.calculate(q);
        const found = Search.rank(q, q.trim() ? [...Apps.list, ...actions] : Apps.list, uses, 40);
        if (engine && q.trim()) found.push({ kind: "web", id: "web", name: q.trim(), detail: engine.name, icon: "search" });
        return sum === null ? found : [{ kind: "sum", id: "sum", name: `${sum}`, detail: I18n.t("launcher.copy"), icon: "calculator" }, ...found];
    }
    onResultsChanged: { current = 0; list.positionViewAtBeginning(); }

    function pick(item: var): void {
        if (!item) return;
        if (item.kind === "app") { Panels.close(); Apps.launch(item.entry); }
        else if (item.kind === "web") { Panels.close(); Quickshell.execDetached(["xdg-open", engine.url + encodeURIComponent(item.name)]); }
        else if (item.kind === "sum") { Panels.close(); Clipboard.copyText(item.name); }
        else { Apps.count(item.id); item.run(); }
    }
    function step(by: int): void {
        current = Math.max(0, Math.min(results.length - 1, current + by));
        list.positionViewAtIndex(current, ListView.Contain);
    }
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    Keys.onTabPressed: step(1)
    Keys.onBacktabPressed: step(-1)

    readonly property int above: Metrics.loose ? Metrics.gap : 0
    readonly property int most: Math.min(Config.values["launcher.rows"], results.length)
    implicitHeight: above * 2 + field.height + Metrics.gap + (most ? rest.tall(most) : none.height)

    Field { id: field; y: root.above; height: Metrics.search; icon: "search"; placeholder: I18n.t("launcher.search"); tab: by => root.step(by); onAccepted: root.pick(root.results[root.current]); onCancelled: Panels.close() }
    Group { id: none; anchors { top: field.bottom; topMargin: Metrics.gap } visible: root.results.length === 0; Note { text: I18n.t("launcher.none") } }
    // The results share one block, cut to whole rows.
    Stone {
        id: rest
        readonly property int pad: Metrics.groupPad
        readonly property int pitch: Metrics.row + list.spacing
        function tall(rows: int): int { return rows * pitch - list.spacing + pad * 2; }
        readonly property int rows: Math.floor((root.height - y - root.above - pad * 2 + list.spacing) / pitch)
        anchors { top: field.bottom; topMargin: Metrics.gap }
        visible: root.results.length > 0
        height: tall(Math.max(1, Math.min(root.most, rows)))
        color: Metrics.loose ? Colors.block : "transparent"
        ListView {
            id: list
            anchors { fill: parent; margins: rest.pad }
            spacing: Metrics.xs
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            snapMode: ListView.SnapToItem
            model: root.results
            delegate: ResultRow { required property int index; current: index === root.current; onPicked: root.pick(modelData); onPointed: root.current = index }
        }
    }
}
