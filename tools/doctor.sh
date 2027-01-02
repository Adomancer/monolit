#!/usr/bin/env bash
# Checks what Monolit needs. Changes nothing. Ends with an error if something required is missing.
root=$(cd "$(dirname "$0")/.." && pwd); bad=0
ok() { printf 'ok    %s\n' "$1"; }
warn() { printf 'note  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; bad=1; }
atleast() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }
version() { "$@" 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1; }

v=$(version qs --version); if [ -z "$v" ]; then fail "quickshell is not installed"; elif atleast 0.3 "$v"; then ok "quickshell $v"; else fail "quickshell $v is too old, 0.3 or newer is needed"; fi
v=$(version Hyprland --version); if [ -z "$v" ]; then fail "Hyprland is not installed"; elif atleast 0.55 "$v"; then ok "Hyprland $v"; else fail "Hyprland $v is too old, 0.55 or newer is needed"; fi
for p in hyprctl $([ -e "$root/packaged" ] || echo git) file gdbus flock setpriv; do command -v $p > /dev/null || fail "$p is missing"; done
while read -r p what; do command -v "$p" > /dev/null && ok "$p" || warn "$p is missing: no $what"; done <<'T'
brightnessctl brightness control
cliphist clipboard history
wl-copy clipboard
hyprsunset night light
grim screenshots
gpu-screen-recorder screen recording
satty drawing on screenshots
tesseract reading text from the screen
cava visualiser
curl lyrics from the internet
mecab Japanese lyrics in Latin letters
uconv other lyrics in Latin letters
notify-send messages after a screenshot
nmcli hidden Wi-Fi networks
T
[ -r /etc/pam.d/login ] && ok "PAM service for the lock screen" || fail "/etc/pam.d/login is missing, the lock screen could not check your password"

hypr=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland.lua
if grep -qs 'monolit\.lua' "$hypr"; then ok "Hyprland loads Monolit"; else warn "$hypr does not load $root/hypr/monolit.lua"; fi
if "$root/bin/monolit" status > /dev/null 2>&1; then
    ok "Monolit is running"
    p=$("$root/bin/monolit" config problem 2>/dev/null); [ -z "$p" ] || fail "config: $p"
else warn "Monolit is not running"; fi
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v systemctl > /dev/null; then
    if systemctl --user -q is-active graphical-session.target; then ok "systemd knows the session, so the portals can start"; else warn "systemd does not know the session: no screen sharing, and some file dialogs stay away. Log out and in again, or run: monolit session start"; fi
    [ -e /usr/share/dbus-1/services/org.freedesktop.impl.portal.desktop.hyprland.service ] || warn "xdg-desktop-portal-hyprland is missing: no screen sharing"
    grep -qs FileChooser /usr/share/xdg-desktop-portal/portals/*.portal /usr/local/share/xdg-desktop-portal/portals/*.portal || warn "xdg-desktop-portal-gtk is missing: some apps cannot open a file dialog"
fi
owner=$(busctl --user status org.freedesktop.Notifications 2>/dev/null | sed -n 's/^CommandLine=//p')
case $owner in "" | *monolit* | *"$root"*) ;; *) warn "another program shows notifications: $owner" ;; esac
twice=$(hyprctl binds -j 2>/dev/null | python3 -c '
import json, sys
seen = {}
for b in json.load(sys.stdin): seen.setdefault((b["modmask"], b["key"].lower(), b["release"], b["submap"]), []).append("monolit" in str(b.get("arg", "")) + str(b.get("description", "")))
print(sum(1 for v in seen.values() if len(v) > 1))' 2>/dev/null)
[ "${twice:-0}" = 0 ] || warn "$twice keys are bound more than once in Hyprland; both actions run"
exit $bad
