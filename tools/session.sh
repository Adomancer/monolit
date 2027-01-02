#!/usr/bin/env bash
# session.sh start: lets systemd know that the desktop runs, unless something else (uwsm, GNOME) already did. session.sh stop: that it ended.
# Never fails: without systemd the shell works all the same, only the portals stay away.
root=$(cd "$(dirname "$0")/.." && pwd); unit=monolit-session.target
ctl() { timeout 10 systemctl --user "$@" > /dev/null 2>&1; }
command -v systemctl > /dev/null || exit 0
case "${1:-}" in
    start)
        # One left over from a Hyprland that crashed has portals that talk to a screen that is gone.
        ctl stop $unit
        ! ctl is-active graphical-session.target || exit 0
        timeout 5 dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE QT_QPA_PLATFORMTHEME > /dev/null 2>&1
        ctl link --runtime --force "$root/systemd/$unit"
        ctl start $unit ;;
    stop) ctl stop $unit ;;
    *) echo "monolit session start | stop" >&2; exit 2 ;;
esac
exit 0
