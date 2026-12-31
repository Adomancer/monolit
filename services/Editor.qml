pragma Singleton
import Quickshell
import Quickshell.Hyprland
import "../logic/layout.mjs" as Logic

// The layout being edited. Nothing is written until save().
Singleton {
    id: root
    property bool active: false
    property string monitor
    property string place: "desktop"
    property var history: Logic.begin(null)
    property string selected
    readonly property var widgets: history.now?.[place] ?? []
    readonly property var current: widgets.find(w => w.id === selected) ?? null
    readonly property bool dirty: history.past.length > 0

    function open(where: string): bool {
        if (!Logic.PLACES.includes(where)) return false;
        Panels.close();
        monitor = Hyprland.focusedMonitor?.name ?? "";
        history = Logic.begin(Layouts.layout);
        place = where;
        selected = "";
        active = true;
        return true;
    }
    function cancel(): void { active = false; }
    function save(): bool { const ok = Layouts.save(history.now); if (ok) active = false; return ok; }
    function show(where: string): void { place = where; selected = ""; }

    function change(next: var): void {
        history = Logic.commit(history, Object.assign({}, history.now, { [place]: Logic.settle(place, next) }));
        if (!current) selected = "";
    }
    function replace(widget: var): void {
        if (JSON.stringify(widget) !== JSON.stringify(widgets.find(w => w.id === widget.id))) change(widgets.map(w => w.id === widget.id ? widget : w));
    }
    function add(type: string): void {
        const t = Logic.TYPES[type], id = Logic.newId(widgets.map(w => w.id));
        change([...widgets, { id, type, style: t.styles[0], anchor: "middle-center", x: 0, y: 0, w: t.size[0], h: t.size[1], options: {} }]);
        selected = id;
    }
    function duplicate(): void {
        if (!current || current.type === "password") return;
        const id = Logic.newId(widgets.map(w => w.id));
        change([...widgets, Object.assign({}, current, { id, x: current.x + 1, y: current.y + 1 })]);
        selected = id;
    }
    function remove(): void { if (current && current.type !== "password") change(widgets.filter(w => w.id !== selected)); }
    function restyle(style: string): void { if (current) replace(Object.assign({}, current, { style })); }
    function setOption(key: string, value: string): void { if (current) replace(Object.assign({}, current, { options: Object.assign({}, current.options, { [key]: value }) })); }
    function preset(name: string): void { change(Logic.preset(name)); selected = ""; }
    function copyOther(): void { change(JSON.parse(JSON.stringify(history.now[place === "lock" ? "desktop" : "lock"]))); selected = ""; }
    function undo(): void { history = Logic.undo(history); if (!current) selected = ""; }
    function redo(): void { history = Logic.redo(history); if (!current) selected = ""; }
    function next(step: int): void {
        if (!widgets.length) return;
        const i = widgets.findIndex(w => w.id === selected);
        selected = widgets[(i + step + widgets.length) % widgets.length].id;
    }
}
