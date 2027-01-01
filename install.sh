#!/usr/bin/env bash
# Installs Monolit for the current user on Fedora or Arch.
#   --dry-run       show what would happen and change nothing
#   --no-packages   skip the package manager
#   --yes           do not ask
# It writes to ~/.local/share/monolit, ~/.local/bin/monolit and one line in hyprland.lua, with a backup.
# Without a Hyprland config it also writes a small hyprland.lua to start from.
set -euo pipefail
main() {
    local dry= packages=1 yes= a
    for a in "$@"; do case $a in --dry-run) dry=1 ;; --no-packages) packages= ;; --yes) yes=1 ;; *) sed -n '2,7p' "$0"; exit 2 ;; esac; done
    local repo=${MONOLIT_REPO:-https://github.com/Adomancer/monolit.git}
    local dir=${XDG_DATA_HOME:-$HOME/.local/share}/monolit bin=$HOME/.local/bin/monolit hypr=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland.lua
    [ "$(id -u)" != 0 ] || die "run this as your normal user, not root"
    # Everything that could stop the install is checked before anything changes.
    local starter=
    if [ ! -e "$hypr" ]; then
        [ ! -L "$hypr" ] || die "$hypr is a link to a file that does not exist"
        [ ! -e "${hypr%.lua}.conf" ] || die "Monolit needs a Lua config, and you have ${hypr%.lua}.conf. Move your settings to hyprland.lua, or rename the old file to let the installer write a new config."
        starter=1
    fi
    if [ -e "$dir" ] && [ "$(git -C "$dir" remote get-url origin 2>/dev/null)" != "$repo" ]; then die "$dir exists and is not Monolit"; fi
    if { [ -e "$bin" ] || [ -L "$bin" ]; } && [ "$(readlink "$bin")" != "$dir/bin/monolit" ]; then die "$bin exists and is not Monolit's"; fi

    if [ "$packages" ]; then
        local id; id=$(. /etc/os-release; echo " $ID ${ID_LIKE:-} ")
        local common=(quickshell hyprland hyprsunset brightnessctl cliphist wl-clipboard grim gpu-screen-recorder tesseract cava icu curl libnotify file git)
        # The new config opens kitty and firefox, xdg-utils opens links and folders; the portal lets apps share the screen.
        [ ! "$starter" ] || common+=(kitty firefox xdg-utils xdg-desktop-portal-hyprland)
        [ ! "$starter" ] || say "Downloads the file manager Ski $ski_version from github.com/ilyamiro/Ski into /usr/local, and opens folders with it"
        case $id in
            *" fedora "*)
                # Fedora's own quickshell is older than 0.3 and lacks parts Monolit needs.
                say "Fedora: adds the COPR repositories errornointernet/quickshell, sdegler/hyprland and arabianq/gpu-screen-recorder, then installs: ${common[*]} qt6-qtsvg mecab mecab-ipadic"
                ask "$yes" "$dry" && for a in errornointernet/quickshell sdegler/hyprland arabianq/gpu-screen-recorder; do run "$dry" sudo dnf -y copr enable "$a"; done && run "$dry" sudo dnf -y install "${common[@]}" qt6-qtsvg mecab mecab-ipadic ;;
            *" arch "*)
                say "Arch: installs ${common[*]} tesseract-data-eng qt6-svg. For Japanese lyrics in Latin letters, add mecab-git and mecab-ipadic from the AUR"
                ask "$yes" "$dry" && run "$dry" sudo pacman -S --needed --noconfirm "${common[@]}" tesseract-data-eng qt6-svg ;;
            *) say "Unknown distribution. Install these yourself: ${common[*]}" ;;
        esac
        case $starter$id in 1*" fedora "* | 1*" arch "*)
            if [ "$dry" ]; then say "would install Ski $ski_version"
            else ski || say "Ski was not installed, so SUPER+E opens nothing yet. The rest goes on."; fi ;;
        esac
    fi
    if [ -d "$dir" ]; then say "Already installed; use 'monolit update' for a newer version"
    else
        run "$dry" git clone -q "$repo" "$dir"
        if [ ! "$dry" ]; then
            a=$(git -C "$dir" tag --list 'v*' --sort=-v:refname | head -1)
            [ -z "$a" ] || git -C "$dir" checkout -q --detach "$a"
        fi
    fi
    run "$dry" mkdir -p "$(dirname "$bin")"
    run "$dry" ln -sfn "$dir/bin/monolit" "$bin"
    # There from the start, so that pictures put in it later show up by themselves.
    [ -e "$HOME/Pictures/Wallpapers" ] || [ -e "${hypr%/hypr/*}/monolit/config.json" ] || run "$dry" mkdir -p "$HOME/Pictures/Wallpapers"
    if grep -qs -- '-- monolit$' "$hypr"; then say "Hyprland already loads Monolit"
    elif [ "$dry" ]; then
        if [ "$starter" ]; then say "would write a new $hypr that loads Monolit"; else say "would add one line to $hypr"; fi
    elif [ "$starter" ]; then
        mkdir -p "$(dirname "$hypr")"
        { starter_config; monolit_line "$dir"; } > "$hypr"
        if ! accepted "$hypr"; then rm "$hypr"; die "Hyprland rejects the new config, so it was removed. Monolit needs Hyprland 0.55 or newer."; fi
        say "Wrote a new Hyprland config: $hypr"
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
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) say "Add ~/.local/bin to your PATH to use the monolit command." ;; esac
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

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + F", hl.dsp.exec_cmd("firefox"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("ski"))
hl.bind("SUPER + Space", hl.dsp.exec_cmd("~/.local/bin/monolit media toggle"), { locked = true })
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("~/.local/bin/monolit lock"), { locked = true })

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
main "$@"
