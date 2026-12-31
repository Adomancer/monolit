#!/usr/bin/env bash
# Installs Monolit for the current user on Fedora or Arch.
#   --dry-run       show what would happen and change nothing
#   --no-packages   skip the package manager
#   --yes           do not ask
# It writes to ~/.local/share/monolit, ~/.local/bin/monolit and one line in hyprland.lua, with a backup.
set -euo pipefail
main() {
    local dry= packages=1 yes= a
    for a in "$@"; do case $a in --dry-run) dry=1 ;; --no-packages) packages= ;; --yes) yes=1 ;; *) sed -n '2,6p' "$0"; exit 2 ;; esac; done
    local repo=${MONOLIT_REPO:-https://github.com/Adomancer/monolit.git}
    local dir=${XDG_DATA_HOME:-$HOME/.local/share}/monolit bin=$HOME/.local/bin/monolit hypr=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland.lua
    [ "$(id -u)" != 0 ] || die "run this as your normal user, not root"
    # Everything that could stop the install is checked before anything changes.
    [ -e "$hypr" ] || die "$hypr not found. Monolit needs Hyprland 0.55 or newer with a Lua config."
    if [ -e "$dir" ] && [ "$(git -C "$dir" remote get-url origin 2>/dev/null)" != "$repo" ]; then die "$dir exists and is not Monolit"; fi
    if { [ -e "$bin" ] || [ -L "$bin" ]; } && [ "$(readlink "$bin")" != "$dir/bin/monolit" ]; then die "$bin exists and is not Monolit's"; fi

    if [ "$packages" ]; then
        local id; id=$(. /etc/os-release; echo " $ID ${ID_LIKE:-} ")
        local common=(quickshell hyprland hyprsunset brightnessctl cliphist wl-clipboard grim gpu-screen-recorder tesseract cava icu curl libnotify file git)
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
    if grep -q -- '-- monolit$' "$hypr"; then say "Hyprland already loads Monolit"
    elif [ "$dry" ]; then say "would add one line to $hypr"
    else
        local backup; backup=$hypr.before-monolit-$(date +%Y%m%d-%H%M%S)
        cp -p "$hypr" "$backup"
        printf '\ndofile("%s/hypr/monolit.lua") -- monolit\n' "$dir" >> "$hypr"
        if command -v Hyprland > /dev/null && ! Hyprland --verify-config --config "$hypr" > /dev/null 2>&1; then
            cp -p "$backup" "$hypr"; die "Hyprland rejects its config with Monolit in it (or did before). $hypr was put back."
        fi
        say "Backup of your Hyprland config: $backup"
    fi
    [ "$dry" ] && exit 0
    say "" "Installed. Log out and in again, or run: monolit start" "Check the setup with: monolit doctor"
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) say "Add ~/.local/bin to your PATH to use the monolit command." ;; esac
}
say() { printf '%s\n' "$@"; }
die() { printf 'monolit: %s\n' "$1" >&2; exit 1; }
run() { local dry=$1; shift; if [ "$dry" ]; then say "would run: $*"; else "$@"; fi; }
# With `curl | bash` the script itself is standard input, so the answer comes from the terminal.
ask() { [ "$1$2" ] && return 0; local answer=; read -rp "Continue? [y/N] " answer < /dev/tty || true; case $answer in y | Y) ;; *) die "stopped, nothing was changed" ;; esac; }
main "$@"
