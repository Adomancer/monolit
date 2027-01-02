# Real GTK 3, GTK 4 and Qt windows in Monolit's colours, in the dark and the light mode. Needs libadwaita, adw-gtk3 and qt6ct.
# Run: WALL=picture.jpg tools/nested.sh tests/colors-session.sh OUTPUT_DIR
out=$1; mkdir -p "$out"; cfg=$MONOLIT_CONFIG_DIR; m=bin/monolit
export XDG_CONFIG_HOME=$cfg/x XDG_STATE_HOME=$cfg/s GSETTINGS_BACKEND=keyfile ADW_DISABLE_PORTAL=1 GTK_A11Y=none NO_AT_BRIDGE=1; mkdir -p "$cfg/x" "$cfg/s"   # the settings of this desktop stay as they are
printf '{"wallpaper": "%s", "look": {"palette": "ocean"}, "accent": "#ffb02e"}' "$WALL" > "$cfg/config.json"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
near() { if python3 -c "
import sys; a, b = [[int(x[i:i + 2], 16) for i in (1, 3, 5)] for x in sys.argv[1:]]; sys.exit(max(abs(p - q) for p, q in zip(a, b)) > 3)" "$2" "$3"; then echo "ok   $1"; else echo "FAIL $1: got $2, wanted $3"; fi; }
# The colour at a place in the picture, then what Monolit calls it.
at() { python3 -c "
import sys; from PIL import Image; print('#%02x%02x%02x' % Image.open(sys.argv[1]).convert('RGB').getpixel((int(sys.argv[2]), int(sys.argv[3]))))" "$@"; }
name() { python3 -c "import json, sys; print(json.load(open('$cfg/colors/colors.json'))['$1'])"; }
tools/apps.sh on > "$out/on.txt"; qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; sleep 2.5
gs() { gsettings get org.gnome.desktop.interface "$1" | tr -d "'"; }
mode() {
    check "$1: the desktop knows" "$(gs color-scheme) $(gs gtk-theme)" "prefer-$1 $2"
    grim -o "$SCREEN" "$out/gtk4-$1.png"; near "$1: GTK 4 window${3:-}" "$(at "$out/gtk4-$1.png" 300 850)" "$(name ink)"
}
python3 tests/gtk-window.py 4 > /dev/null 2>&1 & adw=$!; sleep 1.8
mode dark adw-gtk3-dark; $m mode set light > /dev/null; sleep 1.8; mode light adw-gtk3 ", while open"
kill $adw; python3 tests/gtk-window.py 3 > /dev/null 2>&1 & gtk=$!; sleep 1.8; grim -o "$SCREEN" "$out/gtk3.png"; near "light: GTK 3 window" "$(at "$out/gtk3.png" 300 850)" "$(name ink)"
# A plain Qt window. qt6ct's own window does not change while it is open; others do, three seconds after the file.
mkdir -p "$cfg/window"; printf '//@ pragma UseQApplication\nimport QtQuick\nimport Quickshell\nShellRoot { SystemPalette { id: p } FloatingWindow { color: p.window } }\n' > "$cfg/window/shell.qml"
kill $gtk; QT_QPA_PLATFORMTHEME=qt5ct qs -p "$cfg/window" > /dev/null 2>&1 & qt=$!; sleep 1.8; grim -o "$SCREEN" "$out/qt-light.png"; near "light: Qt window" "$(at "$out/qt-light.png" 300 850)" "$(name ink)"
$m mode toggle > /dev/null; sleep 5; grim -o "$SCREEN" "$out/qt-dark.png"; near "dark: Qt window, while open" "$(at "$out/qt-dark.png" 300 850)" "$(name ink)"; kill $qt
# The shell itself does without the Qt theme, but hands it to what it opens.
kill $shell; sleep .5; mkdir -p "$cfg/data/applications"; printf '[Desktop Entry]\nType=Application\nName=Zzz\nExec=sh -c "echo theme-$QT_QPA_PLATFORMTHEME > %s/opened"\n' "$cfg" > "$cfg/data/applications/zzz.desktop"
XDG_DATA_HOME=$cfg/data QT_QPA_PLATFORMTHEME=qt5ct $m start > /dev/null 2>&1; sleep 2.5
$m panel toggle launcher > /dev/null; sleep .6; python3 tests/type.py zzz; sleep .4; hyprctl dispatch 'hl.dsp.send_shortcut({ mods = "", key = "Return" })' > /dev/null; sleep 1
check "programs get the Qt theme" "$(cat "$cfg/opened" 2> /dev/null)" theme-qt5ct
check "the shell does not" "$(tr '\0' '\n' < "/proc/$(qs list --all | sed -n 's/.*Process ID: //p' | tail -1)/environ" | grep -c '^QT_QPA_PLATFORMTHEME')" 0
check "the command says so" "$($m mode get)" dark
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
