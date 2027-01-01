# Real kitty and Ski following the wallpaper while they are open. Needs WALL and WALL2.
# Run: WALL=a.jpg WALL2=b.jpg tools/nested.sh tests/apps-session.sh OUTPUT_DIR
out=$1; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$out"
export XDG_CONFIG_HOME=$cfg/x XDG_STATE_HOME=$cfg/s MONOLIT_TEST=1; mkdir -p "$cfg/x" "$cfg/s"
printf '{"wallpaper": "%s", "look": {"palette": "%s"}}' "$WALL" "${PALETTE:-midnight}" > "$cfg/config.json"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
# Without this Ski hands its window to a process in the background.
mkdir -p "$cfg/x/ski"; printf '{\n  "theme": "system",\n  "run_in_background": false\n}\n' > "$cfg/x/ski/settings.json"
tools/apps.sh on
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 2.5
cat > "$cfg/one.sh" <<'K'
printf '\n\033[1m  MONOLIT\033[0m  regular and \033[1mbold\033[0m\n\n'
for i in 1 2 3 4 5 6; do printf '  \033[3%sm███ colour %s\033[0m   \033[9%sm███ bright\033[0m\n' $i $i $i; done
printf '\n  ~/project \033[1;32m>\033[0m '; exec sleep 60
K
printf 'new_tab nvim\nlaunch sleep 60\nnew_tab shell\nlaunch sh %s/one.sh\nlaunch sh -c "echo; echo another split; exec sleep 60"\nfocus\n' "$cfg" > "$cfg/session"
check "kitty accepts its config" "$(kitty +runpy "
from kitty.config import load_config
bad = []; load_config('$cfg/x/kitty/kitty.conf', accumulate_bad_lines=bad); print(len(bad))")" 0
kitty -o font_size=14 --session "$cfg/session" > "$out/kitty.log" 2>&1 & kitty=$!; sleep 1
ski "$PWD" > "$out/ski.log" 2>&1 & ski=$!; sleep 3
accent() { sed -n 's/.*"accent": "\(.*\)".*/\1/p' "$1"; }
one=$(accent "$cfg/s/ski/themes/monolit.json"); grim -o "$SCREEN" "$out/apps-1.png"
bin/monolit wallpaper set "$WALL2" > /dev/null; sleep 2.5
# The shell signals every kitty, so in a test it leaves that to us.
kill -USR1 "$kitty"; sleep 1; grim -o "$SCREEN" "$out/apps-2.png"
check "both windows are open" "$(hyprctl clients -j | grep -cE '"class": "(kitty|ski[^"]*)"')" 2
two=$(accent "$cfg/s/ski/themes/monolit.json")
check "Ski gets a new accent" "$([ "$one" ] && [ "$one" != "$two" ] && echo yes)" yes
check "kitty gets the same one" "$(sed -n 's/^cursor //p' "$cfg/colors/kitty.conf")" "$two"
kill "$kitty" "$ski" 2> /dev/null || true
