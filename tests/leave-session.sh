# Stopping and starting again, also right after the shell has read its files anew. Run: WALL=picture.jpg tools/nested.sh tests/leave-session.sh OUTPUT_DIR
out=$1; mkdir -p "$out"; cfg=$MONOLIT_CONFIG_DIR; d=$cfg/repo; cp -r "$PWD" "$d"; m=$d/bin/monolit
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
echo "{\"wallpaper\": \"$WALL\", \"idle\": {\"lock\": 900, \"screenOff\": 900}}" > "$cfg/config.json"; export MONOLIT_TEST_IDLE=1
pid() { qs -p "$d" list 2> /dev/null | sed -n 's/.*Process ID: //p'; }
helpers() { for p in $(pgrep -f 'wl-paste --type|systemd-inhibit --what=sleep|gdbus monitor --system'); do tr '\0' '\n' < "/proc/$p/environ" 2> /dev/null | grep -qx "MONOLIT_CONFIG_DIR=$cfg" && echo "$p"; done | wc -l; }
crashes() { ls ~/.cache/quickshell/crashes 2> /dev/null | wc -l; }
was=$(crashes); $m start > /dev/null 2>&1; sleep 2.5; one=$(pid); check "it runs, with its helpers" "$([ "$one" ] && [ "$(helpers)" -ge 2 ] && echo yes)" yes
for i in 1 2 3 4; do
    [ $i = 4 ] || echo "// $i" >> "$d/shell.qml"       # makes it read everything again
    sleep "0.$((i * 3))"; $m restart > /dev/null 2>&1; sleep 2.2; two=$(pid)
    check "restart $i gives one new shell" "$([ "$two" ] && [ "$two" != "$one" ] && [ "$(echo "$two" | wc -l)" = 1 ] && echo yes)" yes; one=$two
done
notify-send "kept" "until the end"; $m stop; sleep .4
check "stop leaves nothing running" "$(pid)$(helpers)" 0
check "what just came in is on disk" "$(grep -c kept "$MONOLIT_STATE_DIR/notifications.json")" 1
check "nothing crashed" "$(crashes)" "$was"
