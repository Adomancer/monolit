#!/usr/bin/env bash
# Installs Monolit for the current user on Fedora or Arch. Without options it opens a menu.
#   --dry-run       show what would happen and change nothing
#   --no-packages   skip the package manager
#   --yes           do not ask
# It writes to ~/.local/share/monolit, ~/.local/bin/monolit and one line in hyprland.lua, with a backup.
# Without a Hyprland config it also writes a small hyprland.lua to start from.
set -euo pipefail
main() {
    local dry= packages=1 yes= ui= style= a
    for a in "$@"; do case $a in --dry-run) dry=1 ;; --no-packages) packages= ;; --yes) yes=1 ;; *) sed -n '2,7p' "$0"; exit 2 ;; esac; done
    local repo=${MONOLIT_REPO:-https://github.com/Adomancer/monolit.git}
    local dir=${XDG_DATA_HOME:-$HOME/.local/share}/monolit bin=$HOME/.local/bin/monolit hypr=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland.lua
    local settings=${XDG_CONFIG_HOME:-$HOME/.config}/monolit/config.json
    # A package manager put the files here and owns them, so nothing is downloaded or linked; the file says which version it is.
    local packaged= here=${BASH_SOURCE[0]:-}
    if [ "$here" ] && [ -r "$(dirname "$here")/packaged" ]; then
        here=$(cd "$(dirname "$here")" && pwd); packaged=$(cat "$here/packaged")
        [ ! -e "$dir" ] || die "there is another Monolit in $dir. Remove that one first: $dir/bin/monolit uninstall"
        dir=$here bin=$here/bin/monolit
    elif [ -e "${MONOLIT_PACKAGE:-/usr/share/monolit}/packaged" ]; then die "Monolit is already installed as a package. Set it up with: monolit setup"; fi
    [ "$(id -u)" != 0 ] || die "run this as your normal user, not root"
    if [ $# = 0 ] && terminal; then ui=1; trap restore_terminal EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; home; fi
    # Everything that could stop the install is checked before anything changes.
    local starter=
    if [ ! -e "$hypr" ]; then
        [ ! -L "$hypr" ] || die "$hypr is a link to a file that does not exist"
        [ ! -e "${hypr%.lua}.conf" ] || die "Monolit needs a Lua config, and you have ${hypr%.lua}.conf. Move your settings to hyprland.lua, or rename the old file to let the installer write a new config."
        starter=1
    elif untouched_example "$hypr"; then starter=1
    fi
    if [ "$packaged" ]; then :
    elif [ -e "$dir" ] && [ "$(git -C "$dir" remote get-url origin 2>/dev/null)" != "$repo" ]; then die "$dir exists and is not Monolit"; fi
    if [ ! "$packaged" ] && { [ -e "$bin" ] || [ -L "$bin" ]; } && [ "$(readlink "$bin")" != "$dir/bin/monolit" ]; then die "$bin exists and is not Monolit's"; fi

    local family=; case $(. /etc/os-release; echo " $ID ${ID_LIKE:-} ") in *" fedora "*) family=fedora ;; *" arch "*) family=arch ;; esac
    local names=() coprs=() ski= sound= match= sound_packages=
    [ ! "$packages" ] || groups
    if [ "$ui" ]; then
        if [ "$family" ]; then menu many "What should be installed?" "continue" || cancelled; fi
        # Before the next menu takes the place of this one.
        collect
        if [ ! -e "$settings" ]; then choose_style || cancelled; fi
        show_wordmark
    else collect
    fi
    if [ "$packages" ]; then
        # The menu has already shown all this.
        if [ "$ui" ] && [ ! "$dry" ] && [ "$family" ]; then :; else announce; fi
        if [ "$family" ] && [ "${names[*]}$ski" ]; then
            ask "$yes$ui" "$dry"
            [ ! "$ui" ] || [ "$dry" ] || keep_sudo
            [ ! "${names[*]}" ] || task "Packages" install_packages || die "the packages could not be installed"
            if [ ! "$ski" ]; then :
            elif [ "$dry" ]; then say "would install Ski $ski_version"
            else task "File manager Ski" ski || say "Ski was not installed, so SUPER+E opens nothing yet. The rest goes on."; fi
            [ ! "$sound" ] || services || say "Not every service could be turned on. The rest goes on."
            [ ! "$starter" ] || default_apps
        fi
    fi
    if [ "$packaged" ]; then :
    elif [ -d "$dir" ]; then say "Already installed; use 'monolit update' for a newer version"
    else
        task "Monolit" run "$dry" git clone -q "$repo" "$dir" || die "Monolit could not be downloaded"
        if [ ! "$dry" ]; then
            a=$(git -C "$dir" tag --list 'v*' --sort=-v:refname | head -1)
            [ -z "$a" ] || git -C "$dir" checkout -q --detach "$a"
        fi
    fi
    if [ ! "$packaged" ]; then
        run "$dry" mkdir -p "$(dirname "$bin")"
        run "$dry" ln -sfn "$dir/bin/monolit" "$bin"
    fi
    if [ ! "$match" ]; then :
    elif [ "$dry" ]; then say "would give your apps Monolit's look"
    # A release from before this existed does not have it.
    elif [ -x "$dir/tools/apps.sh" ]; then "$dir/tools/apps.sh" on || say "Not every app could be matched. The rest goes on."; fi
    # There from the start, so that pictures put in it later show up by themselves.
    [ -e "$HOME/Pictures/Wallpapers" ] || [ -e "$settings" ] || run "$dry" mkdir -p "$HOME/Pictures/Wallpapers"
    if [ ! "$style" ]; then :
    elif [ "$dry" ]; then say "would set the style $style in $settings"
    else mkdir -p "$(dirname "$settings")"; printf '{\n  "version": 1,\n  "style": "%s"\n}\n' "$style" > "$settings"; fi
    if [ ! "$starter" ] && grep -qs -- '-- monolit$' "$hypr"; then say "Hyprland already loads Monolit"
    elif [ "$dry" ]; then
        if [ "$starter" ]; then say "would write a new $hypr that loads Monolit$([ ! -e "$hypr" ] || echo ", and keep Hyprland's example as a backup")"; else say "would add one line to $hypr"; fi
    elif [ "$starter" ]; then
        local example=
        mkdir -p "$(dirname "$hypr")"
        if [ -e "$hypr" ]; then example=$hypr.before-monolit-$(date +%Y%m%d-%H%M%S); cp -p "$hypr" "$example"; fi
        { starter_config; monolit_line "$dir"; } > "$hypr"
        if ! accepted "$hypr"; then if [ "$example" ]; then mv "$example" "$hypr"; else rm "$hypr"; fi; die "Hyprland rejects the new config, so it was removed. Monolit needs Hyprland 0.55 or newer."; fi
        say "Wrote a new Hyprland config: $hypr"
        [ ! "$example" ] || say "Hyprland's own example was there before. Backup: $example"
    else
        local backup; backup=$hypr.before-monolit-$(date +%Y%m%d-%H%M%S)
        cp -p "$hypr" "$backup"
        monolit_line "$dir" >> "$hypr"
        if ! accepted "$hypr"; then
            cp -p "$backup" "$hypr"; die "Hyprland rejects its config with Monolit in it (or did before). $hypr was put back."
        fi
        say "Backup of your Hyprland config: $backup"
    fi
    ! nvidia_without_driver || say "This computer has an NVIDIA card without NVIDIA's own driver. If Hyprland flickers or does not start, see https://wiki.hypr.land/nvidia/"
    [ "$dry" ] && exit 0
    if [ "$starter" ]; then
        say "" "Installed. Log out and choose Hyprland on the login screen, or run start-hyprland from a text console."
        say "First keys: SUPER+Return terminal, SUPER+D launcher, SUPER+E files, SUPER+Q close window, SUPER+SHIFT+Q leave Hyprland"
    else say "" "Installed. Log out and in again, or run: monolit start"
    fi
    say "Put wallpapers in ~/Pictures/Wallpapers and choose one with SUPER+W"
    say "Check the setup from inside Hyprland with: monolit doctor"
    command -v Hyprland > /dev/null || say "Hyprland itself is not installed yet. Monolit needs 0.55 or newer."
    [ "$packaged" ] || case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) say "Add ~/.local/bin to your PATH to use the monolit command." ;; esac
}
# Neither distribution has Ski. Its RPM clashes with Nautilus over one file, so the archive goes into /usr/local instead.
# To move to a newer release, change both lines; the sum is in SHA256SUMS of that release.
ski_version=0.8.0
ski_sum=74daa4447a04459680c305e6e5fdf2d6e823bfa1dcf0df0b3d6101215f086844
ski() {
    if ! type -P ski > /dev/null; then
        [ "$(uname -m)" = x86_64 ] || { say "Ski has no build for $(uname -m)"; return 1; }
        local tmp code=0; tmp=$(mktemp -d)
        curl -fsSL -o "$tmp/ski.tar.gz" "https://github.com/ilyamiro/Ski/releases/download/v$ski_version/ski-$ski_version-x86_64-linux.tar.gz" &&
            echo "$ski_sum  $tmp/ski.tar.gz" | sha256sum --quiet -c - &&
            tar -xzf "$tmp/ski.tar.gz" -C "$tmp" &&
            sed -i 's|/usr/bin/ski|/usr/local/bin/ski|' "$tmp"/usr/share/dbus-1/services/*.service &&
            chmod -R u=rwX,go=rX "$tmp/usr" &&
            sudo cp -r --preserve=mode "$tmp/usr/." /usr/local/ || code=1
        rm -rf -- "$tmp"
        [ "$code" = 0 ] || return 1
    fi
    xdg-mime default ski.desktop inode/directory
}
# A display device (class 03) made by NVIDIA (vendor 10de), and no nvidia module loaded.
nvidia_without_driver() {
    local sys=${MONOLIT_SYS:-/sys} d
    [ ! -e "$sys/module/nvidia" ] || return 1
    for d in "$sys"/bus/pci/devices/*; do
        [ "$(cat "$d/vendor" 2> /dev/null)" = 0x10de ] && [[ $(cat "$d/class" 2> /dev/null) = 0x03* ]] && return 0
    done
    return 1
}
# Hyprland writes its example as your config when it starts without one. Its keys open programs that are not installed, such as
# dolphin on SUPER+E. Only a copy nobody has changed counts; a line for Monolit from an earlier install does not matter.
untouched_example() {
    local example=${MONOLIT_EXAMPLE:-/usr/share/hypr/hyprland.lua}
    grep -qs 'autogenerated = true' "$1" && [ -r "$example" ] || return 1
    cmp -s <(sed -n '/^-- This is an example/,$p' "$1" | grep -v -e '^$' -e '-- monolit$') <(sed -n '/^-- This is an example/,$p' "$example" | grep -v '^$')
}
monolit_line() { printf '\ndofile("%s/hypr/monolit.lua") -- monolit\n' "$1"; }
# Without Hyprland there is nothing to check the config with.
accepted() { ! command -v Hyprland > /dev/null || Hyprland --verify-config --config "$1" > /dev/null 2>&1; }
# The keyboard layout the system already uses, so that typing a password works the same.
keyboard() { { LC_ALL=C localectl status 2> /dev/null || true; } | sed -n "s/^ *X11 $1: *\([A-Za-z0-9_,-]*\)\$/\1/p"; }
# Uses only keys that hypr/monolit.lua leaves free.
starter_config() {
    local layout variant; layout=$(keyboard Layout); variant=$(keyboard Variant)
    cat << EOF
-- Written by Monolit's installer because there was no Hyprland config. It is yours to change.
-- Every option: https://wiki.hypr.land/configuring/
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
    input = {
        kb_layout = "${layout:-us}", kb_variant = "$variant", kb_options = "grp:alt_shift_toggle",
        accel_profile = "flat",
        touchpad = { natural_scroll = true, disable_while_typing = false },
    },
EOF
    cat << 'EOF'
    -- Monolit's line at the end sets its own gaps, corners and motion over these.
    general = { border_size = 0, gaps_in = 4, gaps_out = 6, float_gaps = 6, resize_on_border = true, extend_border_grab_area = 30 },
    decoration = {
        rounding = 12,
        blur = { enabled = true, size = 8, passes = 2, new_optimizations = true },
        shadow = { enabled = false },
    },
    misc = { focus_on_activate = false, font_family = "JetBrains Mono", disable_hyprland_logo = true, disable_splash_rendering = true },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
for leaf, style in pairs({
    windows = "popin 80%", windowsOut = "popin 80%", workspaces = "slide",
    layers = "fade", layersIn = "fade", layersOut = "fade", specialWorkspaceIn = "fade", specialWorkspaceOut = "fade",
}) do
    hl.animation({ leaf = leaf, enabled = true, speed = 5, bezier = "myBezier", style = style })
end
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "myBezier" })

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"), { description = "key.terminal" })
hl.bind("SUPER + F", hl.dsp.exec_cmd("firefox"), { description = "key.browser" })
hl.bind("SUPER + E", hl.dsp.exec_cmd("ski"), { description = "key.files" })
hl.bind("SUPER + Space", hl.dsp.exec_cmd("~/.local/bin/monolit media toggle"), { locked = true, description = "key.play" })
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("~/.local/bin/monolit lock"), { locked = true, description = "key.lock" })

hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
-- Works even when Monolit itself does not start.
hl.bind("SUPER + SHIFT + Q", hl.dsp.exit())

for side, by in pairs({ left = { -50, 0 }, right = { 50, 0 }, up = { 0, -50 }, down = { 0, 50 } }) do
    hl.bind("SUPER + " .. side, hl.dsp.focus({ direction = side }))
    hl.bind("SUPER + CTRL + " .. side, hl.dsp.window.move({ direction = side }))
    hl.bind("SUPER + SHIFT + " .. side, hl.dsp.window.resize({ x = by[1], y = by[2], relative = true }), { repeating = true })
end
for i = 1, 10 do
    hl.bind("SUPER + " .. i % 10, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i % 10, hl.dsp.window.move({ workspace = i }))
end
-- Hold SUPER and drag: left button moves a window, right button resizes it.
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Monolit's keys and look. Lines of your own after this one win.
EOF
}
say() { printf '%s\n' "$@"; }
die() { printf 'monolit: %s\n' "$1" >&2; exit 1; }
run() { local dry=$1; shift; if [ "$dry" ]; then say "would run: $*"; else "$@"; fi; }
# With `curl | bash` the script itself is standard input, so the answer comes from the terminal.
ask() { [ "$1$2" ] && return 0; local answer=; read -rp "Continue? [y/N] " answer < /dev/tty || true; case $answer in y | Y) ;; *) die "stopped, nothing was changed" ;; esac; }

# What can be installed, as items for the menu. Without the menu, everything that is on here gets installed.
# Apps and system parts are on for a new Hyprland config only: who has a config has chosen them already.
groups() {
    # Without the image formats Qt shows no WebP. xdg-utils opens links and folders; the portals let apps share the screen and ask for a file.
    local core="quickshell hyprland hyprsunset brightnessctl cliphist wl-clipboard grim cava curl libnotify file git xdg-utils" hypr_copr=sdegler/hyprland
    [ ! "$starter" ] || core+=" xdg-desktop-portal-hyprland xdg-desktop-portal-gtk"
    local lyrics="icu mecab mecab-ipadic" ocr=tesseract aur= themes="adw-gtk3-theme qt6ct qt5ct"
    local fonts="jetbrains-mono-fonts google-noto-color-emoji-fonts google-noto-sans-cjk-fonts"
    sound_packages="pipewire wireplumber NetworkManager bluez upower pipewire-pulseaudio"
    if [ "$family" = arch ]; then
        core+=" qt6-svg qt6-imageformats" ocr+=" tesseract-data-eng" lyrics=icu aur=" For Japanese, add mecab-git and mecab-ipadic from the AUR."
        themes="adw-gtk-theme qt6ct qt5ct"
        fonts="ttf-jetbrains-mono noto-fonts noto-fonts-emoji noto-fonts-cjk"
        sound_packages="pipewire wireplumber networkmanager bluez bluez-utils upower"
        # It cannot be installed next to PulseAudio, and one conflict stops every package.
        pacman -Qq pulseaudio > /dev/null 2>&1 || sound_packages+=" pipewire-pulse"
    else core+=" qt6-qtsvg qt6-qtimageformats"; fi
    menu_reset
    item 1 "Hyprland and Quickshell" "$core" "What Monolit runs on. Leave this on unless you installed them yourself." "errornointernet/quickshell $hypr_copr"
    item "$starter" "Sound, network and battery" "$sound_packages" "The panels for sound, Wi-Fi, Bluetooth and battery need these. Most desktops have them already."
    item "$starter" "Fonts" "$fonts" "For the terminal, emoji, and Chinese, Japanese and Korean lyrics."
    item 1 "Screen recording" gpu-screen-recorder "Record the screen with SUPER+Print." arabianq/gpu-screen-recorder
    item 1 "Copy text from the screen" "$ocr" "Select a picture or video and copy the words in it with SHIFT+Print."
    item 1 "Lyrics in Latin letters" "$lyrics" "Spells lyrics in other scripts the way they sound.$aur"
    item "$starter" "Terminal and browser" "kitty firefox" "The new Hyprland config opens these with SUPER+Return and SUPER+F."
    [ ! "$family" ] || item "$starter" "File manager Ski" @ski "Opens folders, and SUPER+E in the new Hyprland config. Version $ski_version is downloaded from github.com/ilyamiro/Ski into /usr/local; no package manager updates it."
    item "$starter" "Matching apps" @match "Gives kitty, Ski, GTK and Qt programs Monolit's colours, which follow the wallpaper. Your files are backed up first; undo it with: monolit apps off"
    item "$starter" "Themes for older GTK and Qt" "$themes" "What GTK 3 and Qt programs need to take those colours."
    item "$starter" "Viewers" "loupe mpv papers" "Loupe for pictures, mpv for video and music, Papers for PDF."
    item "" "Extras" "gnome-text-editor satty btop" "A text editor, Satty to draw on screenshots, and btop to see what the computer is doing." "$hypr_copr"
}
# item "1 if on" LABEL "PACKAGES" TEXT "COPRS"
item() {
    local text=$4
    [[ $3 = @* ]] || text+=" Packages: $3."
    [ "$family" != fedora ] || [ ! "${5:-}" ] || text+=" COPR: $5."
    menu_add "$3" "$2" "$text" "$1"; m_copr+=("${5:-}")
}
# Arch, and Fedora without a desktop, leave these off after installing them. They start with the next boot.
services() {
    local unit other
    # A second network program would fight with the one in use.
    for other in systemd-networkd dhcpcd iwd connman; do ! systemctl -q is-enabled "$other" 2> /dev/null || break; other=; done
    for unit in bluetooth NetworkManager; do
        ! systemctl -q is-enabled "$unit" 2> /dev/null || continue
        if [ "$unit" = NetworkManager ] && [ "$other" ]; then say "NetworkManager stays off because $other is in use; the network panel needs NetworkManager"; continue; fi
        run "$dry" sudo systemctl enable "$unit" || return 1
        [ "$dry" ] || say "$unit starts with the next boot"
    done
}
# Only for what was installed here, and never over a choice made before.
default_apps() {
    case " ${names[*]} " in *" firefox "*) opens "firefox org.mozilla.firefox" x-scheme-handler/http x-scheme-handler/https text/html ;; esac
    case " ${names[*]} " in *" papers "*)
        opens org.gnome.Papers application/pdf
        opens org.gnome.Loupe image/png image/jpeg image/webp image/gif image/avif image/svg+xml
        opens mpv video/mp4 video/x-matroska video/webm video/quicktime audio/mpeg audio/flac audio/ogg audio/mp4 audio/x-wav ;;
    esac
}
# opens "DESKTOP FILES TO TRY" TYPES
opens() {
    local app type apps=${MONOLIT_APPS:-/usr/share/applications}
    for app in $1; do [ ! -e "$apps/$app.desktop" ] || break; app=; done
    shift
    [ "$app" ] && [ ! "$dry" ] || return 0
    for type in "$@"; do grep -qsF "$type=" "${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list" || xdg-mime default "$app.desktop" "$type" || true; done
}
announce() {
    [ ! "$ski" ] || say "Downloads the file manager Ski $ski_version from github.com/ilyamiro/Ski into /usr/local, and opens folders with it"
    [ "${names[*]}" ] || return 0
    case $family in
        # Fedora's own quickshell is older than 0.3 and lacks parts Monolit needs.
        fedora) say "Fedora: adds the COPR repositories ${coprs[*]:-(none)}, then installs: ${names[*]}" ;;
        arch) say "Arch: installs ${names[*]}. For Japanese lyrics in Latin letters, add mecab-git and mecab-ipadic from the AUR" ;;
        *) say "Unknown distribution. Install these yourself: ${names[*]}" ;;
    esac
}
# Turns the items that are on into names, coprs and ski.
collect() {
    local i c
    for i in "${!m_key[@]}"; do
        [ "${m_on[i]}" ] || continue
        case ${m_key[i]} in @ski) ski=1; continue ;; @match) match=1; continue ;; esac
        # shellcheck disable=SC2206
        names+=(${m_key[i]})
        [ "${m_key[i]}" != "$sound_packages" ] || sound=1
        for c in ${m_copr[i]}; do [[ " ${coprs[*]} " = *" $c "* ]] || coprs+=("$c"); done
    done
}
install_packages() {
    local c
    if [ "$family" = arch ]; then run "$dry" sudo pacman -S --needed --noconfirm "${names[@]}"; return; fi
    for c in "${coprs[@]}"; do run "$dry" sudo dnf -y copr enable "$c" || return 1; done
    run "$dry" sudo dnf -y install "${names[@]}"
}

# The first screen. Returns to go on with installing; everything else ends here.
home() {
    menu_reset
    local missing=
    if [ "$packaged" ]; then grep -qs -- '-- monolit$' "$hypr" || missing="Not set up yet"
    elif [ "$(readlink "$bin" || true)" != "$dir/bin/monolit" ] || [ ! -x "$dir/bin/monolit" ]; then missing="Not installed yet"; fi
    if [ "$missing" ]; then
        menu_add install "Install" "Choose what to install first. Nothing changes until then."
        menu_add preview "Preview" "Choose the same way, then only show what would happen."
        menu one "$missing" "choose" || cancelled
        [ "$choice" != preview ] || dry=1
        return 0
    fi
    local title; title=${packaged:-$(git -C "$dir" describe --tags --always 2> /dev/null || true)}
    if timeout 3 "$bin" status > /dev/null 2>&1; then
        title+=", running"
        menu_add restart "Restart" "Stop Monolit and start it again."
        menu_add stop "Stop" "Stop Monolit until you start it or log in again."
    else
        title+=", stopped"
        [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || menu_add start "Start" "Run Monolit in the background."
    fi
    [ "$packaged" ] || menu_add update "Update" "Move to the newest release. Your settings stay."
    [ "$packaged" ] || [ ! -s "$dir/.git/monolit-previous" ] || menu_add rollback "Roll back" "Return to the version before the last update."
    menu_add doctor "Check the setup" "Look for missing programs, old versions and keys that are bound twice. Changes nothing."
    menu_add install "Install again" "Add packages you left out, or put back the line in hyprland.lua. Your settings stay."
    menu_add uninstall "Uninstall" "Take Monolit out of Hyprland$([ "$packaged" ] || echo " and delete it"). The next screen asks about your settings."
    menu one "$title" "choose" || exit 0
    case $choice in
        install) return 0 ;;
        uninstall)
            menu_reset
            menu_add keep "Uninstall, keep my settings" "Settings and widget layouts stay in ${settings%/*}. Packages stay installed."
            menu_add purge "Uninstall, delete my settings too" "Also deletes ${settings%/*}. This cannot be undone. Packages stay installed."
            menu one "Uninstall Monolit?" "uninstall" || cancelled
            if [ "$choice" = purge ]; then exec "$bin" uninstall --purge; else exec "$bin" uninstall; fi ;;
        *) exec "$bin" "$choice" ;;
    esac
}
choose_style() {
    menu_reset
    menu_add stones "Stones" "Panels are loose blocks, each with its own job. Switch at any time with SUPER+SHIFT+S."
    menu_add carved "Carved" "One mass: panels pour out of the bar. Switch at any time with SUPER+SHIFT+S."
    menu_add slabs "Slabs" "Everything floats, one slab per panel. Switch at any time with SUPER+SHIFT+S."
    menu one "Which style do you want to start with?" "$([ "$dry" ] && echo preview || echo install)" || return 1
    style=$choice
}
cancelled() { say "Nothing was changed."; exit 0; }

# The menu is plain bash, because it has to work on a system with nothing installed yet.
# It reads /dev/tty: with `curl | bash` the script itself is standard input.
terminal() { [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && { : < /dev/tty; } 2> /dev/null; }
bold= dim= accent= plain=
wordmark=(MONOLIT) mark_cur=">" mark_on="[x]" mark_off="[ ]" arrows="up/down" frames=("|" / - "\\")
look() {
    bold=$'\e[1m' dim=$'\e[2m' plain=$'\e[0m'
    if [ -z "${NO_COLOR:-}" ]; then case ${COLORTERM:-} in truecolor | 24bit) accent=$'\e[38;2;255;178;122m' ;; *) accent=$'\e[33m' ;; esac; fi
    # The text console has no glyphs for these.
    [ "$(locale charmap 2> /dev/null || true)" = UTF-8 ] && [ "$TERM" != linux ] || return 0
    wordmark=("██▄ ▄██ ▄█▀▀█▄ ██▄ ██ ▄█▀▀█▄ ██    ██ ▀▀██▀▀" "██▀█▀██ ██  ██ ██▀███ ██  ██ ██    ██   ██" "██   ██ ▀█▄▄█▀ ██  ██ ▀█▄▄█▀ ██▄▄▄ ██   ██")
    mark_cur="▌" mark_on="■" mark_off="□" arrows="↑↓" frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
}
show_wordmark() { printf '\n'; printf '  %s\n' "${wordmark[@]}"; printf '\n'; }
tty_old= spin_pid= sudo_pid=
restore_terminal() {
    [ -z "$spin_pid" ] || kill "$spin_pid" 2> /dev/null || true
    [ -z "$sudo_pid" ] || kill "$sudo_pid" 2> /dev/null || true
    [ -z "$tty_old" ] || { stty "$tty_old" < /dev/tty; printf '\e[?1049l'; }
    printf '\e[0m\e[?25h'
}
m_key=() m_label=() m_text=() m_on=() m_copr=() choice=
menu_reset() { m_key=() m_label=() m_text=() m_on=() m_copr=(); }
# menu_add KEY LABEL TEXT [1 if on]
menu_add() { m_key+=("$1"); m_label+=("$2"); m_text+=("$3"); m_on+=("${4:-}"); }
# menu one|many TITLE "WORD FOR ENTER". "one" leaves the key in $choice, "many" leaves its answer in m_on. Fails when cancelled.
menu() {
    local mode=$1 title=$2 enter=$3 cur=0 top=0 n=${#m_key[@]} size= old= rows=24 cols=80 view room width i key rest line frame text
    [ "$plain" ] || look
    tty_old=$(stty -g < /dev/tty); stty -echo -icanon < /dev/tty
    printf '\e[?1049h\e[?25l'
    while :; do
        size=$(stty size < /dev/tty 2> /dev/null || echo 24 80)
        if [ "$size" != "$old" ]; then
            old=$size rows=${size% *} cols=${size#* }
            # A serial line reports 0 0.
            [ "$rows" -gt 0 ] || rows=24; [ "$cols" -gt 0 ] || cols=80
            printf '\e[2J'
        fi
        width=$((cols > 80 ? 72 : cols > 18 ? cols - 8 : 10))
        mapfile -t text < <(fold -s -w "$width" <<< "${m_text[cur]}")
        # On a small screen the wordmark goes first, then the text under the list, then the list scrolls.
        local head=("${wordmark[@]}" ""); [ "$rows" -ge 20 ] && [ "$cols" -ge 50 ] || head=()
        room=$((rows - ${#head[@]} - 5)); view=$((n < room ? n : room)); [ "$view" -gt 0 ] || view=1
        [ "$cur" -ge "$top" ] || top=$cur
        [ "$cur" -lt $((top + view)) ] || top=$((cur - view + 1))
        [ "$top" -le $((n - view)) ] || top=$((n - view))
        room=$((room - view))

        frame=$'\e[H\e[K\n'
        for line in "${head[@]}"; do frame+="  $line"$'\e[K\n'; done
        frame+="  $bold${title:0:cols - 3}$plain"$'\e[K\n\e[K\n'
        for ((i = top; i < top + view; i++)); do
            line=${m_label[i]:0:cols > 14 ? cols - 12 : 2}
            if [ "$mode" = many ]; then if [ "${m_on[i]}" ]; then line="$accent$mark_on$plain $line"; else line="$dim$mark_off $line$plain"; fi; fi
            if [ "$i" = "$cur" ]; then line="$accent$mark_cur$plain $bold${line//"$plain"/"$plain$bold"}$plain"; else line="  $line"; fi
            frame+="  $line"$'\e[K\n'
        done
        frame+=$'\e[K\n'
        for ((i = 0; i < ${#text[@]} && i < room; i++)); do frame+="    $dim${text[i]}$plain"$'\e[K\n'; done
        line="$arrows move   enter $enter   q quit"; [ "$mode" = one ] || line="$arrows move   space on/off   a all   enter $enter   q quit"
        printf '%s' "$frame"$'\e[J\e['"$rows;1H    $dim${line:0:cols > 6 ? cols - 5 : 1}$plain"

        # Wakes up each second to follow a resized window.
        key= i=0; IFS= read -rsn1 -t 1 key < /dev/tty || i=$?
        if [ "$i" -gt 128 ]; then continue; elif [ "$i" -gt 0 ]; then key=q; fi
        if [ "$key" = $'\e' ]; then
            rest=; IFS= read -rsn2 -t 0.05 rest < /dev/tty || true
            case $rest in "[A" | OA) key=k ;; "[B" | OB) key=j ;; "") key=q ;; *) continue ;; esac
        fi
        case $key in
            k) cur=$(((cur + n - 1) % n)) ;;
            j) cur=$(((cur + 1) % n)) ;;
            " ") if [ "${m_on[cur]}" ]; then m_on[cur]=; else m_on[cur]=1; fi ;;
            a) rest=; for i in "${m_on[@]}"; do [ "$i" ] || rest=1; done; for i in "${!m_on[@]}"; do m_on[i]=$rest; done ;;
            "" | q) break ;;
        esac
    done
    stty "$tty_old" < /dev/tty; tty_old=
    printf '\e[?1049l\e[?25h'
    [ "$key" != q ] || return 1
    choice=${m_key[cur]}
}

# task LABEL COMMAND: in the menu version one line with a spinner, and the output goes to a log. Otherwise only the command.
task() {
    local label=$1 code=0 log=${XDG_STATE_HOME:-$HOME/.local/state}/monolit/install.log; shift
    if [ ! "$ui" ] || [ "$dry" ]; then "$@"; return; fi
    mkdir -p "$(dirname "$log")"
    printf '\n== %s, %s\n' "$label" "$(date)" >> "$log"
    printf '\e[?25l'
    spin "$label" & spin_pid=$!
    "$@" >> "$log" 2>&1 < /dev/null || code=$?
    kill "$spin_pid" 2> /dev/null || true; wait "$spin_pid" 2> /dev/null || true; spin_pid=
    printf '\r\e[K\e[?25h'
    if [ "$code" = 0 ]; then say "  $accent$mark_on$plain $label"; return 0; fi
    # Only what this step wrote.
    say "  $bold! $label$plain" "$(awk '/^== / { n = 0; next } { l[n++] = $0 } END { for (i = n > 8 ? n - 8 : 0; i < n; i++) print "    " l[i] }' "$log")" "    Full log: $log"
    return "$code"
}
spin() {
    local i=0 start=$SECONDS; trap - EXIT; trap 'exit 0' TERM INT
    while :; do
        printf '\r\e[K  %s%s%s %s  %s%ds%s' "$accent" "${frames[i++ % ${#frames[@]}]}" "$plain" "$1" "$dim" $((SECONDS - start)) "$plain"
        sleep 0.1
    done
}
# Asks for the password once, before the spinner would hide the question, and keeps it valid.
keep_sudo() {
    sudo -v < /dev/tty || die "installing packages needs sudo; nothing was changed"
    # Some systems never remember the password. Then the plain output has to stay visible.
    if ! sudo -n true 2> /dev/null; then ui=; return; fi
    ( trap - EXIT; trap 'kill $! 2> /dev/null; exit 0' TERM; while :; do sleep 50 & wait $!; sudo -n -v || exit 0; done ) > /dev/null 2>&1 < /dev/null &
    sudo_pid=$!
}
main "$@"
