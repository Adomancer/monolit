"""A pretend UPower on its own system bus. Reads lines "on|off PERCENT SECONDS_LEFT" from standard input."""
import sys
from gi.repository import Gio, GLib
V = GLib.Variant
DEV = {"NativePath": V("s", "BAT0"), "Model": V("s", "Fake"), "Type": V("u", 2), "PowerSupply": V("b", True), "IsPresent": V("b", True), "State": V("u", 1), "Percentage": V("d", 80),
       "TimeToEmpty": V("x", 0), "TimeToFull": V("x", 0), "Energy": V("d", 40), "EnergyFull": V("d", 50), "EnergyCapacity": V("d", 50), "EnergyRate": V("d", 9), "ChangeRate": V("d", 9), "IsRechargeable": V("b", True), "Capacity": V("d", 100), "HealthSupported": V("b", False), "HealthPercentage": V("d", 0), "IconName": V("s", "battery")}
UP = {"OnBattery": V("b", False), "DaemonVersion": V("s", "1.0"), "LidIsClosed": V("b", False), "LidIsPresent": V("b", False)}
props = lambda d: "".join(f'<property name="{k}" type="{v.get_type_string()}" access="read"/>' for k, v in d.items())
node = Gio.DBusNodeInfo.new_for_xml(f"""<node><interface name="org.freedesktop.UPower">{props(UP)}<method name="EnumerateDevices"><arg direction="out" type="ao"/></method><method name="GetDisplayDevice"><arg direction="out" type="o"/></method>
<signal name="DeviceAdded"><arg type="o"/></signal></interface><interface name="org.freedesktop.UPower.Device">{props(DEV)}</interface></node>""")
bus, root = Gio.bus_get_sync(Gio.BusType.SYSTEM), "/org/freedesktop/UPower"
display = root + "/devices/DisplayDevice"
call = lambda c, s, path, iface, method, args, inv: inv.return_value(V("(ao)", ([],)) if method == "EnumerateDevices" else V("(o)", (display,)))
get = lambda c, s, path, iface, prop: (DEV if iface.endswith("Device") else UP)[prop]
bus.register_object(root, node.lookup_interface("org.freedesktop.UPower"), call, get, None)
bus.register_object(display, node.lookup_interface("org.freedesktop.UPower.Device"), None, get, None)
changed = lambda path, iface, d: bus.emit_signal(None, path, "org.freedesktop.DBus.Properties", "PropertiesChanged", V("(sa{sv}as)", (iface, d, [])))
def line(*_):
    text = sys.stdin.readline().split()
    if not text: return False
    on, percent, left = text[0] == "on", float(text[1]), int(text[2])
    UP["OnBattery"] = V("b", on); DEV.update(State=V("u", 2 if on else 1), Percentage=V("d", percent), TimeToEmpty=V("x", left))
    changed(display, "org.freedesktop.UPower.Device", {k: DEV[k] for k in ("State", "Percentage", "TimeToEmpty")}); changed(root, "org.freedesktop.UPower", {"OnBattery": UP["OnBattery"]})
    return True
Gio.bus_own_name_on_connection(bus, "org.freedesktop.UPower", 0, None, None)
GLib.io_add_watch(sys.stdin.fileno(), GLib.IO_IN, line)
GLib.MainLoop().run()
