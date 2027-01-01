#!/usr/bin/env bash
# Gives kitty and Ski Monolit's look and lets their colours follow the wallpaper.
#   on      adds two lines to kitty.conf, after a backup, and chooses the theme "Monolit" in Ski
#   off     puts both back
#   sync    hands new colours to what is connected; the shell runs this when its colours change
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
conf=${XDG_CONFIG_HOME:-$HOME/.config} state=${XDG_STATE_HOME:-$HOME/.local/state}
colors=${MONOLIT_CONFIG_DIR:-$conf/monolit}/colors own=${MONOLIT_STATE_DIR:-$state/monolit}
kitty=$conf/kitty/kitty.conf ski=$conf/ski/settings.json theme=$state/ski/themes/monolit.json
mark='# monolit: look and colours, "monolit apps off" removes this line and the two below'
say() { printf '%s\n' "$@"; }
have() { command -v "$1" > /dev/null; }
reload_kitty() { [ "${MONOLIT_TEST:-}" = 1 ] || pkill -USR1 -x kitty || true; }
# Replaces the file in one step, and writes through a link.
put() { local to; to=$(readlink -f "$1"); cat > "$to.monolit-new"; [ ! -e "$to" ] || chmod --reference="$to" "$to.monolit-new"; mv "$to.monolit-new" "$to"; }
without_lines() { awk -v mark="$mark" '$0 == mark { skip = 2; next } skip > 0 { skip--; next } { print }' "$1"; }
ski_theme() { sed -n 's/^  "theme": "\([^"]*\)",\{0,1\}$/\1/p' "$ski" 2> /dev/null | head -1; }
set_ski_theme() { sed "s/^  \"theme\": \"[^\"]*\"/  \"theme\": \"$1\"/" "$ski" | put "$ski"; }
sync() {
    if [ -e "$theme" ] && [ -s "$colors/ski.json" ]; then put "$theme" < "$colors/ski.json"; fi
    reload_kitty
}
case "${1:-}" in
    on)
        if have kitty; then
            mkdir -p "$(dirname "$kitty")"
            [ -e "$kitty" ] || printf 'font_size 13\n' > "$kitty"
            if ! grep -qxF "$mark" "$kitty"; then cp -p "$kitty" "$kitty.before-monolit-$(date +%Y%m%d-%H%M%S)"; fi
            # kitty complains about an include that is not there, and the shell may not have run yet.
            mkdir -p "$colors"; [ -e "$colors/kitty.conf" ] || : > "$colors/kitty.conf"
            { without_lines "$kitty"; say "$mark" "include $root/apps/kitty.conf" "include $colors/kitty.conf"; } | put "$kitty"
            say "kitty has Monolit's look"
        else say "kitty is not installed"; fi
        if have ski; then
            mkdir -p "$(dirname "$theme")" "$(dirname "$ski")" "$own"
            # Until the shell has written the real colours, the theme is Ski's own dark one under this name.
            [ -e "$theme" ] || say '{ "name": "Monolit" }' > "$theme"
            [ -e "$ski" ] || printf '{\n  "theme": "system"\n}\n' > "$ski"
            now=$(ski_theme)
            if [ "$now" = custom:monolit ]; then say "Ski has Monolit's look"
            elif [ "$now" ]; then say "$now" > "$own/ski-theme"; set_ski_theme custom:monolit; say "Ski has Monolit's look"
            else say "Ski's settings could not be read; choose the theme Monolit in its settings"; fi
        else say "Ski is not installed"; fi
        sync ;;
    off)
        if grep -qsxF "$mark" "$kitty"; then without_lines "$kitty" | put "$kitty"; say "kitty is back to your own look"; fi
        if [ "$(ski_theme)" = custom:monolit ]; then set_ski_theme "$(cat "$own/ski-theme" 2> /dev/null || echo system)"; say "Ski is back to its old theme"; fi
        rm -f "$theme" "$own/ski-theme"
        reload_kitty ;;
    sync) sync ;;
    *) say "monolit apps on | off" >&2; exit 2 ;;
esac
