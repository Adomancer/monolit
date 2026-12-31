# Monolit

A desktop shell for Hyprland, built with Quickshell. Black slabs slide in from the screen edges, each with one giant piece of type. One accent colour comes from your wallpaper and marks only what is active.

> **Not released yet.** It has been tested in a nested Hyprland session on one Fedora 44 laptop, not in daily use.

## What is in it

- **Three styles,** switched live: carved (one mass, panels pour out of the bar), slabs (everything floats), stones (panels are loose blocks)
- **Bar:** workspaces, current song or window title, tray, status, clock
- **Left slab:** launcher with calculator and actions, clipboard history
- **Right slabs:** volume, brightness and quick toggles, network, audio, calendar and weather, music, power
- **Wallpaper picker** with live preview
- **Lyrics** that follow the song, word by word when the timing exists, with Japanese, Korean and other scripts in Latin letters. Six looks: three quiet ones, and three that move with every word
- **Desktop widgets and lock screen** from the same set, arranged in a built-in editor
- **Screenshots, reading text from the screen, screen recording**
- **Settings window** with search: colours, size, roundness, opacity, fonts, what the bar holds and where, window gaps, places for pop-ups. In English and Indonesian

## Requirements

- Hyprland 0.55 or newer with a Lua config (`hyprland.lua`)
- Quickshell 0.3 or newer. Fedora's own package is older; the installer uses a COPR.
- Fedora or Arch for the installer. On other systems, install the programs yourself and use `--no-packages`.

## Install

```sh
git clone https://github.com/Adomancer/monolit.git
cd monolit
./install.sh --dry-run   # shows every step, changes nothing
./install.sh
```

It writes to `~/.local/share/monolit` and `~/.local/bin/monolit`, and adds one line to `hyprland.lua` after making a backup. Turn off your current bar, launcher and notification program yourself, then run `monolit doctor`: it also reports keys that are bound twice.

`monolit update` moves to the newest release, `monolit rollback` goes back, and `monolit uninstall` removes it.

## Keys

| Key | Opens |
|---|---|
| `SUPER+D` / `C` / `W` | Launcher / clipboard / wallpaper |
| `SUPER+B` / `N` / `V` / `S` / `M` | System / network / audio / today / music |
| `SUPER+U` | Screen time |
| `CTRL+ALT+P` / `SUPER+L` | Power / lock |
| `Print` / `SHIFT+Print` / `SUPER+Print` | Screenshot / copy text / record |
| `SUPER+SHIFT+E` / `SUPER+H` | Widget editor / settings |
| `SUPER+SHIFT+S` | Next style |
| `SUPER+A` / `SUPER+R` | Hide the bar / restart the shell |

Put your own `hl.*` lines after Monolit's line in `hyprland.lua` to change them. `monolit help` lists every command.

## Files and network

- Settings: `~/.config/monolit/config.json`. Widget layouts: `layout.json` next to it. A broken file is reported and never overwritten.
- Window options in Settings are sent to Hyprland only once you change them; until then your own `hyprland.lua` decides.
- Monitor settings you keep go to `monitors.json` in the same folder and are sent to Hyprland at start; without that file your own config decides.
- Weather asks open-meteo.com about the city you enter; without a city it asks nothing.
- Lyrics send the title and artist to lrclib.net, and to NetEase (music.163.com) for the time of each word. You can turn off either in Settings. Spelling them in Latin letters happens on your computer, with `mecab` and `uconv`.
- Screen time keeps app names and durations in `~/.local/state/monolit/usage.json`, never window titles, and sends nothing. You can turn it off or clear it in Settings.
- Set `apps.colors` to write colour files to `~/.config/monolit/colors/`. Use them with `include ~/.config/monolit/colors/kitty.conf` in kitty or an `@import` in `gtk.css`.

## Development

```sh
node --test 'tests/*.test.mjs'                 # logic
node tools/check-tokens.mjs                    # no colours or sizes outside theme/
tests/install.sh                               # installer, in a throwaway home
for p in panels launcher windows widgets texts lock; do tools/nested.sh tests/geometry-session.sh /tmp/out slabs $p & done; wait   # overlaps, cut text, corners
for p in window controls carved slabs stones look; do tools/nested.sh tests/settings-session.sh /tmp/out $p & done; wait   # needs WALL too
WALL=/path/to/picture.jpg tools/nested.sh tests/m5-session.sh /tmp/out   # a surface, in its own Hyprland
```

## License

Monolit is licensed under the [GNU General Public License v3.0](LICENSE). The bundled fonts keep their own licences: Sofia Sans (OFL) and Phosphor (MIT), see `assets/fonts`.
