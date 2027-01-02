#!/usr/bin/env bash
# Gives kitty, Ski, GTK and Qt programs Monolit's look and lets their colours follow the wallpaper.
#   on      adds two lines to kitty.conf and one to both gtk.css, after a backup, chooses the theme "Monolit" in Ski
#           and the colours in qt5ct and qt6ct, and tells the desktop about light, dark and the accent
#   off     puts everything back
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
backup() { [ ! -s "$1" ] || cp -p "$1" "$1.before-monolit-$(date +%Y%m%d-%H%M%S)"; }
writable() { local to; to=$(readlink -f "$1") && { [ -w "$to" ] || { [ ! -e "$to" ] && [ -w "$(dirname "$to")" ]; }; }; }

css_mark='/* monolit: colours, "monolit apps off" removes this line and the one below */'
without_css() { awk -v mark="$css_mark" '$0 == mark { skip = 1; next } skip { skip = 0; next } { print }' "$1"; }
# gtk_on VERSION FILE: an @import only counts at the top.
gtk_on() {
    local css=$conf/gtk-$1/gtk.css url
    mkdir -p "$conf/gtk-$1" "$colors"; [ -e "$colors/$2" ] || : > "$colors/$2"
    writable "$css" || { say "GTK ${1%.0} keeps its look: $css cannot be written"; return 0; }
    [ -e "$css" ] || : > "$css"
    grep -qxF "$css_mark" "$css" || backup "$css"
    url=$(printf %s "$colors/$2" | sed 's/%/%25/g; s/ /%20/g; s/#/%23/g; s/"/%22/g')
    { say "$css_mark" "@import url(\"file://$url\");"; without_css "$css"; } | put "$css"
    say "GTK ${1%.0} programs have Monolit's colours from their next start"
}
gtk_off() {
    local css=$conf/gtk-$1/gtk.css
    grep -qsxF "$css_mark" "$css" || return 0
    without_css "$css" | put "$css"
    [ -s "$css" ] || [ -L "$css" ] || rm -f "$css"
    say "GTK ${1%.0} is back to its own colours"
}
has_theme() { local d; for d in "${XDG_DATA_HOME:-$HOME/.local/share}/themes" "$HOME/.themes" "${MONOLIT_THEMES:-/usr/share/themes}"; do [ ! -d "$d/$1" ] || return 0; done; return 1; }

# The desktop's own settings. The old ones wait in a file, one "key value" per line; it also says that we are connected.
iface=org.gnome.desktop.interface before=$own/desktop-before
desktop_on() {
    local k v
    have gsettings && gsettings get $iface color-scheme > /dev/null 2>&1 || { say "gsettings is missing: programs are not told about light and dark"; return 0; }
    mkdir -p "$own"
    [ -e "$before" ] || { for k in color-scheme gtk-theme accent-color; do v=$(gsettings get $iface $k 2> /dev/null) || continue; say "$k $v"; done > "$before.new"; mv "$before.new" "$before"; }
}
desktop_off() {
    local k v
    [ -e "$before" ] || return 0
    while read -r k v; do gsettings set $iface "$k" "$v" || true; done < "$before"
    rm -f "$before"; say "Light, dark and the accent of the desktop are as they were"
}
want() { [ "$(gsettings get $iface "$1" 2> /dev/null)" = "'$2'" ] || gsettings set $iface "$1" "$2" 2> /dev/null || true; }
desktop_sync() {
    local mode accent
    [ -e "$before" ] && [ -s "$colors/desktop" ] || return 0
    read -r mode accent < "$colors/desktop"
    want accent-color "$accent"; want color-scheme "prefer-$mode"
    [ "$mode" = dark ] && mode=-dark || mode=
    ! has_theme "adw-gtk3$mode" || want gtk-theme "adw-gtk3$mode"
}

# ini_get FILE KEY and ini_set FILE KEY [VALUE], in the section [Appearance]; without a value the key goes.
ini_get() { awk -v k="$2" '/^\[/ { on = $0 == "[Appearance]" } on && index($0, k "=") == 1 { print substr($0, length(k) + 2); exit }' "$1" 2> /dev/null; }
ini_set() {
    K=$2 V=${3-} GONE=$([ $# -gt 2 ] || echo 1) awk '
        function add() { if (!done && !ENVIRON["GONE"]) print ENVIRON["K"] "=" ENVIRON["V"]; done = 1 }
        /^\[/ { on = $0 == "[Appearance]"; print; if (on) { seen = 1; add() } next }
        on && index($0, ENVIRON["K"] "=") == 1 { next }
        { print }
        END { if (!seen && !ENVIRON["GONE"]) { print "[Appearance]"; add() } }' "$1" | put "$1"
}
qt_on() {
    local v=$1 file=$conf/$1/$1.conf k
    have "$v" || return 1
    mkdir -p "$conf/$v" "$colors" "$own"; [ -e "$colors/qt.conf" ] || : > "$colors/qt.conf"
    [ -e "$file" ] || : > "$file"
    writable "$file" || { say "$v keeps its colours: $file cannot be written"; return 0; }
    if [ ! -e "$own/$v-before" ]; then
        backup "$file"
        for k in color_scheme_path custom_palette; do say "$k=$(ini_get "$file" $k)"; done > "$own/$v-before"
    fi
    ini_set "$file" custom_palette true; ini_set "$file" color_scheme_path "$colors/qt.conf"
    say "Programs made with Qt ${v:2:1} have Monolit's colours after the next login"
}
qt_off() {
    local file=$conf/$1/$1.conf k v
    [ -e "$own/$1-before" ] || return 0
    # Another scheme chosen since then stays.
    if [ "$(ini_get "$file" color_scheme_path)" = "$colors/qt.conf" ]; then
        while IFS='=' read -r k v; do if [ "$v" ]; then ini_set "$file" "$k" "$v"; else ini_set "$file" "$k"; fi; done < "$own/$1-before"
    fi
    rm -f "$own/$1-before"; say "$1 is back to its own colours"
}
# Both look at their own file, not at the colours in it.
qt_sync() { local v; for v in qt5ct qt6ct; do [ ! -e "$own/$v-before" ] || [ ! -e "$conf/$v/$v.conf" ] || touch "$conf/$v/$v.conf"; done; }

sync() {
    if [ -e "$theme" ] && [ -s "$colors/ski.json" ]; then put "$theme" < "$colors/ski.json"; fi
    desktop_sync
    qt_sync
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
        desktop_on
        gtk_on 4.0 gtk4.css
        if has_theme adw-gtk3; then gtk_on 3.0 gtk.css; else say "GTK 3 keeps its look: the theme adw-gtk3 is not installed"; fi
        qt=; for v in qt6ct qt5ct; do ! qt_on $v || qt=1; done
        [ "$qt" ] || say "Qt keeps its look: neither qt6ct nor qt5ct is installed"
        # A shell that runs already writes its colours again when it is asked; one that does not will at its start.
        [ "${MONOLIT_TEST:-}" = 1 ] || timeout 2 qs -p "$root" ipc call mode write > /dev/null 2>&1 || true
        sync ;;
    off)
        if grep -qsxF "$mark" "$kitty"; then without_lines "$kitty" | put "$kitty"; say "kitty is back to your own look"; fi
        if [ "$(ski_theme)" = custom:monolit ]; then set_ski_theme "$(cat "$own/ski-theme" 2> /dev/null || echo system)"; say "Ski is back to its old theme"; fi
        rm -f "$theme" "$own/ski-theme"
        gtk_off 4.0; gtk_off 3.0; qt_off qt6ct; qt_off qt5ct; desktop_off
        reload_kitty ;;
    sync) sync ;;
    *) say "monolit apps on | off" >&2; exit 2 ;;
esac
