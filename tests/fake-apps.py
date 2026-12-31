"""A pretend music player and tray icon for the test session. Prints what the shell asks of them."""
import os, sys, time
from gi.repository import Gio, GLib

V, start, state = GLib.Variant, time.time(), {"playing": True, "offset": 65.0}
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
say = lambda *a: print(*a, flush=True)
position = lambda: state["offset"] + (time.time() - start if state["playing"] else 0)
B = lambda names, t: "".join(f'<property name="{n}" type="{t}" access="read"/>' for n in names.split())
XML = f"""<node>
<interface name="org.mpris.MediaPlayer2">{B("CanQuit CanRaise HasTrackList", "b")}{B("Identity DesktopEntry", "s")}{B("SupportedUriSchemes SupportedMimeTypes", "as")}<method name="Raise"/><method name="Quit"/></interface>
<interface name="org.mpris.MediaPlayer2.Player">{B("PlaybackStatus LoopStatus", "s")}{B("Rate Volume MinimumRate MaximumRate", "d")}{B("Shuffle CanGoNext CanGoPrevious CanPlay CanPause CanSeek CanControl", "b")}<property name="Metadata" type="a{{sv}}" access="read"/><property name="Position" type="x" access="read"/>
<method name="Next"/><method name="Previous"/><method name="Play"/><method name="Pause"/><method name="PlayPause"/><method name="Stop"/><method name="Seek"><arg direction="in" type="x"/></method><method name="SetPosition"><arg direction="in" type="o"/><arg direction="in" type="x"/></method></interface>
<interface name="org.kde.StatusNotifierItem">{B("Category Id Title Status IconName", "s")}<property name="Menu" type="o" access="read"/><property name="ItemIsMenu" type="b" access="read"/><method name="Activate"><arg direction="in" type="i"/><arg direction="in" type="i"/></method></interface>
<interface name="com.canonical.dbusmenu"><property name="Version" type="u" access="read"/><property name="Status" type="s" access="read"/>
<method name="GetLayout"><arg direction="in" type="i"/><arg direction="in" type="i"/><arg direction="in" type="as"/><arg direction="out" type="u"/><arg direction="out" type="(ia{{sv}}av)"/></method>
<method name="AboutToShow"><arg direction="in" type="i"/><arg direction="out" type="b"/></method><method name="Event"><arg direction="in" type="i"/><arg direction="in" type="s"/><arg direction="in" type="v"/><arg direction="in" type="u"/></method></interface>
</node>"""
node = Gio.DBusNodeInfo.new_for_xml(XML)
meta = {"mpris:trackid": V("o", "/t/1"), "xesam:title": V("s", os.environ.get("TITLE", "Tinggal Kita Berdua")), "xesam:artist": V("as", [os.environ.get("ARTIST", "Contoh Artis")]), "mpris:length": V("x", int(os.environ.get("LENGTH", "215")) * 1000000), "mpris:artUrl": V("s", "file://" + sys.argv[1])}
PROPS = {
    "org.mpris.MediaPlayer2": lambda p: {"Identity": V("s", "Fake"), "DesktopEntry": V("s", "fake"), "SupportedUriSchemes": V("as", []), "SupportedMimeTypes": V("as", [])}.get(p, V("b", False)),
    "org.mpris.MediaPlayer2.Player": lambda p: {"PlaybackStatus": V("s", "Playing" if state["playing"] else "Paused"), "LoopStatus": V("s", "None"), "Shuffle": V("b", False), "Metadata": V("a{sv}", meta), "Position": V("x", int(position() * 1e6))}.get(p, V("b", True) if p.startswith("Can") else V("d", 1)),
    "org.kde.StatusNotifierItem": lambda p: {"Category": V("s", "ApplicationStatus"), "Id": V("s", "fake"), "Title": V("s", "Fake app"), "Status": V("s", "Active"), "IconName": V("s", "kitty"), "Menu": V("o", "/m"), "ItemIsMenu": V("b", False)}[p],
    "com.canonical.dbusmenu": lambda p: V("u", 3) if p == "Version" else V("s", "normal"),
}
item = lambda i, kids=(), **k: V("(ia{sv}av)", (i, {a.replace("_", "-"): V("s" if isinstance(b, str) else "b" if isinstance(b, bool) else "i", b) for a, b in k.items()}, list(kids)))
MENU = {0: lambda: item(0, [item(1, label="Open window"), item(2, label="Sync", toggle_type="checkmark", toggle_state=1), item(3, type="separator"), item(4, label="Accounts", children_display="submenu"), item(5, label="Unavailable", enabled=False), item(6, label="Quit")]),
        4: lambda: item(4, [item(7, label="Personal"), item(8, label="Work")], label="Accounts", children_display="submenu")}

def call(c, sender, path, iface, method, args, inv):
    say(method, *([args.unpack()[0]] if method in ("SetPosition", "Event") and iface else []))
    if method == "GetLayout": return inv.return_value(V.new_tuple(V("u", 1), MENU.get(args.unpack()[0], MENU[0])()))
    if method == "AboutToShow": return inv.return_value(V("(b)", (False,)))
    if method in ("PlayPause", "Play", "Pause"):
        state["offset"] = position(); state["playing"] = not state["playing"]; globals()["start"] = time.time()
        c.emit_signal(None, path, "org.freedesktop.DBus.Properties", "PropertiesChanged", V("(sa{sv}as)", (iface, {"PlaybackStatus": V("s", "Playing" if state["playing"] else "Paused")}, [])))
    inv.return_value(None)
get = lambda c, s, path, iface, prop: PROPS[iface](prop)
for path, names in {"/org/mpris/MediaPlayer2": ("org.mpris.MediaPlayer2", "org.mpris.MediaPlayer2.Player"), "/StatusNotifierItem": ("org.kde.StatusNotifierItem",), "/m": ("com.canonical.dbusmenu",)}.items():
    for n in names: bus.register_object(path, node.lookup_interface(n), call, get, None)
Gio.bus_own_name_on_connection(bus, "org.mpris.MediaPlayer2.fake", 0, None, None)
Gio.bus_own_name_on_connection(bus, "org.kde.StatusNotifierItem-1-1", 0, None, None)
def tray(*_): bus.call("org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher", "org.kde.StatusNotifierWatcher", "RegisterStatusNotifierItem", V("(s)", ("org.kde.StatusNotifierItem-1-1",)), None, 0, -1, None, None)
Gio.bus_watch_name_on_connection(bus, "org.kde.StatusNotifierWatcher", 0, tray, None)
GLib.MainLoop().run()
