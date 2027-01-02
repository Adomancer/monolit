#!/usr/bin/env bash
# Connects kitty, Ski, GTK and Qt to Monolit's colours and lets them go again, in a throwaway home with stand-ins for the programs.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/home/dots" "$t/home/.config/kitty" "$t/home/.config/ski"
for p in kitty ski qt5ct qt6ct; do printf '#!/bin/sh\n' > "$t/fake/$p"; chmod +x "$t/fake/$p"; done
# Keeps each setting in a file, and says it the way gsettings does.
mkdir -p "$t/gs" "$t/themes/adw-gtk3" "$t/themes/adw-gtk3-dark"; export MONOLIT_THEMES=$t/themes
cat > "$t/fake/gsettings" <<S
#!/bin/sh
case \$1 in get) cat "$t/gs/\$3" ;; set) v=\${4#\'}; echo "'\${v%\'}'" > "$t/gs/\$3" ;; esac
S
chmod +x "$t/fake/gsettings"; echo "'default'" > "$t/gs/color-scheme"; echo "'Adwaita'" > "$t/gs/gtk-theme"; echo "'blue'" > "$t/gs/accent-color"
gs() { cat "$t/gs/color-scheme" "$t/gs/gtk-theme" "$t/gs/accent-color" | tr -d "'" | tr '\n' ' '; }
export HOME=$t/home PATH=$t/fake:$PATH MONOLIT_TEST=1; unset XDG_CONFIG_HOME XDG_STATE_HOME MONOLIT_CONFIG_DIR MONOLIT_STATE_DIR
k=$HOME/.config/kitty/kitty.conf; s=$HOME/.config/ski/settings.json; theme=$HOME/.local/state/ski/themes/monolit.json; colors=$HOME/.config/monolit/colors
# A kitty.conf that is a link, as in many dotfiles.
printf 'font_size 16\n' > "$HOME/dots/kitty.conf"; ln -s "$HOME/dots/kitty.conf" "$k"
printf '{\n  "theme": "nord",\n  "scale": 1.0\n}\n' > "$s"; cp "$k" "$t/k"; cp "$s" "$t/s"
bin/monolit apps on > /dev/null; check "on" "$(grep -c "include " "$k") $(sed -n 's/.*"theme": "\(.*\)",/\1/p' "$s") $(ls "$theme")" "2 custom:monolit $theme"
check "the link stays, with a backup" "$(readlink "$k") $(cat "$k".before-monolit-*)" "$HOME/dots/kitty.conf font_size 16"
bin/monolit apps on > /dev/null; check "twice changes nothing" "$(grep -c "include " "$k") $(ls "$k".before-monolit-* | wc -l) $(cat "$HOME/.local/state/monolit/ski-theme")" "2 1 nord"
mkdir -p "$colors"; echo '{ "accent": "#123456" }' > "$colors/ski.json"; tools/apps.sh sync; check "new colours reach Ski" "$(cat "$theme")" '{ "accent": "#123456" }'
echo 'font_size 20' >> "$k"; bin/monolit apps off > /dev/null; check "off, and later lines stay" "$(cat "$k" | tr '\n' ' ')$(cmp "$s" "$t/s" && echo same)" "font_size 16 font_size 20 same"
check "nothing is left behind" "$(ls "$theme" "$HOME/.local/state/monolit/ski-theme" 2> /dev/null)" ""
tools/apps.sh sync; check "without a connection Ski is left alone" "$(ls "$theme" 2> /dev/null)" ""
rm "$k" "$s"; bin/monolit apps on > /dev/null; check "without any config" "$(head -1 "$k") $(grep -c custom:monolit "$s")" "font_size 13 1"
# GTK, Qt and the desktop, from a clean start.
bin/monolit apps off > /dev/null; c=$HOME/.config; rm -rf "$c/gtk-4.0" "$c/gtk-3.0" "$c/qt6ct" "$c/qt5ct"; mkdir -p "$c/gtk-4.0" "$c/qt6ct"
echo 'button { color: red; }' > "$c/gtk-4.0/gtk.css"; printf '[Appearance]\nicon_theme=Mine\ncustom_palette=false\n\n[Fonts]\ngeneral=x\n' > "$c/qt6ct/qt6ct.conf"
cp "$c/gtk-4.0/gtk.css" "$t/g4"; cp "$c/qt6ct/qt6ct.conf" "$t/q6"; echo "light orange" > "$colors/desktop"
bin/monolit apps on > /dev/null; bin/monolit apps on > /dev/null
check "GTK imports the colours first" "$(sed -n 2,9p "$c/gtk-4.0/gtk.css" | tr '\n' ' ')$(grep -c import "$c/gtk-3.0/gtk.css")" "@import url(\"file://$colors/gtk4.css\"); button { color: red; } 1"
check "Qt uses the scheme and keeps the rest" "$(grep -cE "^(color_scheme_path=$colors/qt.conf|custom_palette=true|icon_theme=Mine|general=x)$" "$c/qt6ct/qt6ct.conf") $(grep -c = "$c/qt6ct/qt6ct.conf") $(grep -c = "$c/qt5ct/qt5ct.conf")" "4 4 2"
check "the desktop is light" "$(gs)" "prefer-light adw-gtk3 orange "
echo "dark blue" > "$colors/desktop"; tools/apps.sh sync; check "and dark" "$(gs)" "prefer-dark adw-gtk3-dark blue "
bin/monolit apps off > /dev/null; check "everything is as it was" "$(cmp "$c/gtk-4.0/gtk.css" "$t/g4" && ls "$c/gtk-3.0")$(grep -v '^$' "$c/qt6ct/qt6ct.conf" | sort | cmp - <(grep -v '^$' "$t/q6" | sort) && gs)" "default Adwaita blue "
echo "light red" > "$colors/desktop"; tools/apps.sh sync; check "and stays so" "$(gs)$(ls "$HOME/.local/state/monolit")" "default Adwaita blue "
