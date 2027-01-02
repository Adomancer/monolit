# Stopping lets go of the idle monitors while the compositor is still there. Run: WALL=picture.jpg tools/nested.sh tests/leave-session.sh OUTPUT_DIR
out=$1; mkdir -p "$out"; log=$out/wayland.log
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
echo "{\"wallpaper\": \"$WALL\", \"idle\": {\"lock\": 900, \"screenOff\": 900}}" > "$MONOLIT_CONFIG_DIR/config.json"; export MONOLIT_TEST_IDLE=1
WAYLAND_DEBUG=client qs -p "$PWD" --no-color > "$log" 2>&1 & shell=$!; sleep 3
made=$(grep -c 'get_idle_notification' "$log"); check "idleness is watched" "$([ "$made" -ge 2 ] && echo yes)" yes
bin/monolit stop > /dev/null; wait $shell; check "it ends well" $? 0
check "every monitor is gone before the end" "$(sed '/Exiting due to IPC/,$d' "$log" | grep -c 'ext_idle_notification_v1.*destroy()')" "$(grep -c 'ext_idle_notification_v1.*destroy()' "$log")"
check "and there were some" "$([ "$(grep -c 'ext_idle_notification_v1.*destroy()' "$log")" -ge 2 ] && echo yes)" yes
