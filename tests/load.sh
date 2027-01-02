#!/usr/bin/env bash
# Starts the real shell on a screen that exists only in memory and opens every panel in one style, without Hyprland or a
# graphics card. Needs sway and quickshell. Usage: tests/load.sh [STYLE] [MODE] [OUTPUT_DIR]
cd "$(dirname "$0")/.." || exit 1
style=${1:-stones} mode=${2:-dark} out=${3:-}
if [ -z "${MONOLIT_LOAD:-}" ]; then
    for p in sway qs dbus-run-session; do command -v "$p" > /dev/null || { echo "skip loading the shell: no $p"; exit 0; }; done
    MONOLIT_LOAD=1 exec dbus-run-session --config-file=tools/nested-bus.conf "$0" "$style" "$mode" "$out"
fi
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; bad=1; fi; }
t=$(mktemp -d); chmod 700 "$t"; bad=0; out=${out:-$t}; mkdir -p "$out"
trap 'kill -KILL $shell $sway 2> /dev/null; rm -rf -- "$t"' EXIT
unset HYPRLAND_INSTANCE_SIGNATURE DISPLAY WAYLAND_DISPLAY SWAYSOCK
export XDG_RUNTIME_DIR=$t LANG=C.UTF-8 LIBGL_ALWAYS_SOFTWARE=1 WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
export MONOLIT_TEST=1 MONOLIT_CONFIG_DIR=$t/config MONOLIT_STATE_DIR=$t/state MONOLIT_CACHE_DIR=$t/cache; mkdir -p "$t/config" "$t/state" "$t/cache"
# A copy has no rights of its own: a container does not let the real one have them.
cp "$(command -v sway)" "$t/sway"; printf 'output * resolution 1920x1080\n' > "$t/sway.conf"
"$t/sway" -c "$t/sway.conf" > "$out/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do sleep .1; WAYLAND_DISPLAY=$(cd "$t" && ls -d wayland-? 2> /dev/null | head -1); [ -z "$WAYLAND_DISPLAY" ] || break; done
[ "$WAYLAND_DISPLAY" ] || { echo "FAIL sway did not start"; cat "$out/sway.log"; exit 1; }
export WAYLAND_DISPLAY
printf '{"style": "%s", "look": {"mode": "%s"}, "wallpapers": "%s", "wallpaper": "%s"}' "$style" "$mode" "$PWD/.github/showcase" "$PWD/.github/social.jpg" > "$t/config/config.json"
log=$out/shell.log; qs -p "$PWD" --no-color > "$log" 2>&1 & shell=$!
ipc() { timeout 10 qs -p "$PWD" ipc call "$@" 2>&1; }
for _ in $(seq 60); do sleep .25; ! grep -q 'Configuration Loaded' "$log" || break; done
check "the shell starts" "$(grep -c 'Configuration Loaded' "$log")" 1
if [ $bad = 1 ]; then cat "$log"; exit 1; fi
sleep 1
for p in $(sed -n 's/.*property list<string> names: \[\(.*\)\].*/\1/p' services/Panels.qml | tr -d '",'); do
    ipc panel toggle "$p" > /dev/null; sleep 1
    check "$p opens" "$(ipc panel active)" "$p"
    check "$p lies right" "$(ipc geometry report)" ""
    ! command -v grim > /dev/null || grim "$out/$p.png"
    ipc panel close > /dev/null; sleep .4
done
check "it is still the same shell" "$(kill -0 $shell && echo yes)" yes
# What is missing here, such as a battery or an answer from hyprctl, only makes the services speak. Anything from our own files counts.
check "no QML warnings" "$(grep -E '\.qml|Error:' "$log" | grep -vE 'INFO|DEBUG|(monitors|shortcuts) could not be read' | sort | uniq -c | head -20)" ""
exit $bad
