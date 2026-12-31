# The lock screen, inside the test session only. Run: tools/nested.sh tests/m5-session.sh OUTPUT_DIR
# A copy of the repo gets a stand-in PAM rule (password "abc"), so the real password is never involved.
out=$1; copy=$MONOLIT_CONFIG_DIR/repo; mkdir -p "$copy/pam"
cp -r bin components i18n logic services surfaces theme widgets assets lock.qml shell.qml "$copy"; cd "$copy" || exit 1
printf '#!/bin/sh\nread -r p; [ "$p" = abc ]\n' > pam/check; chmod +x pam/check
printf 'auth required pam_exec.so expose_authtok quiet %s/pam/check\naccount required pam_permit.so\n' "$copy" > pam/test
sed -i "s|config: \"login\"|configDirectory: \"$copy/pam\"; config: \"test\"|" lock.qml
echo "{\"wallpaper\": \"$WALL\"}" > "$MONOLIT_CONFIG_DIR/config.json"; echo '{ broken' > "$MONOLIT_CONFIG_DIR/layout.json"
m=$copy/bin/monolit
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"\", key = \"$1\" })" > /dev/null; sleep .07; }
type() { for k in $1; do key "$k"; done; }
lockpid() { pgrep -f "qs -p $copy/lock.qml" | head -1; }
t0=$(date +%s%3N); $m lock --wait; echo "locked after $(( $(date +%s%3N) - t0 )) ms"; check "locked" "$(hyprctl locked)" true
sleep 1.2; shot lock; type "a b c d"; shot lock-typed; key Return; sleep 2.2; shot lock-wrong; check "wrong password keeps it locked" "$(hyprctl locked)" true
type "a b c"; key BackSpace; key Return; sleep 2.2; check "Backspace works, still wrong" "$(hyprctl locked)" true
first=$(lockpid); kill -9 "$first"; check "killed lock leaves it locked" "$(hyprctl locked)" true; sleep 1.5
second=$(lockpid); [ -n "$second" ] && [ "$second" != "$first" ] && echo "ok   a new lock took over" || echo "FAIL no new lock"; shot lock-again
hyprctl output create headless SECOND > /dev/null; sleep .8; check "locked with a second monitor" "$(hyprctl locked)" true; grim -o SECOND "$out/lock-second.png"; hyprctl output remove SECOND > /dev/null; sleep .5
echo "lock idle: $(sh "$OLDPWD/tools/measure.sh" "$(lockpid)" 3 2>/dev/null || bash "$OLDPWD/tools/measure.sh" "$(lockpid)" 3)"
type "a b c"; key Return; sleep 1.2; check "right password unlocks" "$(hyprctl locked)" false; check "lock process is gone" "$(lockpid)" ""
# Widgets that cannot load must not take the lock with them.
echo 'Broken {' > surfaces/lock/LockContent.qml; $m lock --wait; sleep 1; check "locks without its widgets" "$(hyprctl locked)" true; shot lock-plain
type "a b c"; key Return; sleep 1.2; check "and still unlocks" "$(hyprctl locked)" false
