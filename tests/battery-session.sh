# Battery warnings, with a pretend UPower. Run: WALL=picture.jpg tools/nested.sh tests/battery-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$out"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
echo "{\"wallpaper\": \"$WALL\", \"notifications\": {\"timeout\": 1500}}" > "$cfg/config.json"
dbus-daemon --config-file=tools/nested-bus.conf --address="unix:path=$cfg/system" --nofork & bus=$!
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=$cfg/system; sleep .3
mkfifo "$cfg/upower"; python3 tests/fake-upower.py < "$cfg/upower" & fake=$!; exec 7> "$cfg/upower"; sleep .7
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; trap 'kill $shell $fake $bus' EXIT; sleep 2.5
set_to() { echo "$*" >&7; sleep 1.8; }
seen() { hyprctl layers | grep -c monolit-notifications; }   # a popup is on screen
count() { $m notifications count; }
set_to on 40 9000; check "nothing at 40" "$(count)" 0
set_to on 15 1500; check "a warning when low" "$(count)" 1; grim -o "$SCREEN" "$out/low.png"
set_to on 14 1400; sleep .6; check "only one, and it leaves the screen" "$(count) $(seen)" "1 0"
set_to on 5 240; check "almost empty takes its place" "$(count) $(seen)" "1 1"; sleep 1.5; check "and stays on screen" "$(seen)" 1; grim -o "$SCREEN" "$out/critical.png"
set_to off 5 0; check "the charger takes it back" "$(count) $(seen)" "0 0"
set_to off 3 0; check "plugged in says nothing" "$(count)" 0
$m config set battery.warn false > /dev/null; set_to on 4 200; check "off is off" "$(count)" 0
# The pretend system bus has no network and no Bluetooth.
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|quickshell.network|org.bluez' "$out/shell.log" | sort | uniq -c)" ""
