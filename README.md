<div align="center">

<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/lockup-dark.svg">
    <img src="assets/logo/lockup.svg" alt="Monolit" width="420">
  </picture>
</h1>

A desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).
Black stone, giant type, and one accent colour taken from your wallpaper.

[![Hyprland 0.55 or newer](https://img.shields.io/badge/Hyprland-0.55+-ffb27a?style=for-the-badge&labelColor=0b0b10&color=ffb27a)](https://hyprland.org)
[![Quickshell 0.3 or newer](https://img.shields.io/badge/Quickshell-0.3+-ffb27a?style=for-the-badge&labelColor=0b0b10&color=ffb27a)](https://quickshell.org)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-ffb27a?style=for-the-badge&labelColor=0b0b10&color=ffb27a)](LICENSE)

[Workspaces](#workspaces-and-wallpapers) · [Styles](#three-styles) · [Lyrics](#lyrics-that-move) · [Panels](#panels) · [More](#more-of-it) · [Install](#install) · [Keys](#keys) · [Development](#development)

<img src=".github/showcase/tour.webp" alt="A tour: launcher, system, music and calendar panels, every workspace at once, the wall of wallpapers, and light mode">

</div>

> [!NOTE]
> **Early release.** Tested on one Fedora 44 laptop. Arch and setups with several monitors have had little testing.

## Workspaces and wallpapers

Both fill the screen, and both start and end as your desktop: it steps back into its place, and what you choose grows into it.

<div align="center">

**Every workspace is a pillar** with one stone for each window. The open one spreads into a small desktop with living windows. `SUPER+Tab`

<img src=".github/showcase/overview.webp" alt="Workspaces as numbered pillars; the open one shows its windows, and one of them is moved to the next workspace">

**Wallpapers are a wall of pictures**, near ones in similar colours. The accent follows while you look around. `SUPER+W`

<img src=".github/showcase/wall.webp" alt="A wall of wallpapers; the chosen one is large, and grows into the desktop at the end">

</div>

## Three styles

Switched live with `SUPER+SHIFT+S`, even while a panel is open.

<div align="center">

<img src=".github/showcase/styles.webp" alt="The same music panel in stones, carved, slabs and stones again">

</div>

| Style | What it does |
|---|---|
| **Stones** | Panels are loose blocks, each with its own job |
| **Carved** | One mass: panels pour out of the bar |
| **Slabs** | Everything floats, one slab per panel |

Each of them is dark or light, or changes by the clock. kitty, GTK and Qt programs can [take the same colours](#files-and-network).

<div align="center">

<img src=".github/showcase/light-music.webp" alt="Slabs in light mode, with the music panel open" width="75%">

</div>

## Lyrics that move

Lyrics follow the song word by word when the timing exists, on springs that keep up when you pause or skip. Japanese, Korean and other scripts can be shown in Latin letters. There are three quiet looks (stack, strip, list) and three that move with every word:

<div align="center">

**Blocks**: the word being sung pushes its neighbours aside

<img src=".github/showcase/lyrics-blocks.webp" alt="Blocks: each word is a block, and the one being sung widens and fills with colour">

**Giant**: letters roll in and land on the beat

<img src=".github/showcase/lyrics-giant.webp" alt="Giant: a few words fill the card while colour sweeps across it">

**Pile**: every new line pushes the old ones up

<img src=".github/showcase/lyrics-pile.webp" alt="Pile: the current line is large, older lines shrink above it">

</div>

## Panels

One key each. They slide in from the edge and hold one thing.

<table>
  <tr>
    <td width="25%"><img src=".github/showcase/music.webp" alt="Music panel with cover, controls and lyrics"></td>
    <td width="25%"><img src=".github/showcase/today.webp" alt="Today panel with calendar and weather"></td>
    <td width="25%"><img src=".github/showcase/wellbeing.webp" alt="Screen time by day, hour and app"></td>
    <td width="25%"><img src=".github/showcase/system.webp" alt="System panel with volume, brightness and quick toggles"></td>
  </tr>
  <tr>
    <td align="center">Music · <code>SUPER+M</code></td>
    <td align="center">Today · <code>SUPER+S</code></td>
    <td align="center">Screen time · <code>SUPER+U</code></td>
    <td align="center">System · <code>SUPER+B</code></td>
  </tr>
</table>

## More of it

<table>
  <tr>
    <td width="50%"><img src=".github/showcase/launcher.webp" alt="Launcher with search results"></td>
    <td width="50%"><img src=".github/showcase/lock.webp" alt="Lock screen with clock, password field and music"></td>
  </tr>
  <tr>
    <td align="center">Launcher, with calculator and actions</td>
    <td align="center">Lock screen</td>
  </tr>
  <tr>
    <td><img src=".github/showcase/editor.webp" alt="Desktop editor with the widgets you can add"></td>
    <td><img src=".github/showcase/keys.webp" alt="List of shortcuts with a search field"></td>
  </tr>
  <tr>
    <td align="center">Editor for desktop and lock screen widgets</td>
    <td align="center">Every shortcut, your own ones too</td>
  </tr>
</table>

<div align="center">

<img src=".github/showcase/settings.webp" alt="The first page of Settings, a wall of stones" width="75%">

Settings open on a wall that shows how things are now. A stone opens its page, and a small desktop shows what you change

</div>

Also in it:

- **Bar** with workspaces, current song or window title, tray, status and clock, arranged the way you want
- **Clipboard history,** network, audio and power panels
- **Notifications** that are still there after a restart, for a week
- **Screenshots** you can draw on, reading text from the screen, screen recording
- **Displays:** resolution, refresh rate and scale, which go back by themselves if you do not confirm
- **Night light,** by hand or by the clock
- **English and Indonesian**

<sub>Recorded from the running shell with made-up content: the song, its words, the screen time, the notifications and the wallpapers were made for these pictures.</sub>

## Requirements

- Hyprland 0.55 or newer with a Lua config (`hyprland.lua`). On Fedora and Arch the installer brings both if you have neither.
- Quickshell 0.3 or newer. Fedora's own package is older; the installer uses a COPR.
- Fedora or Arch for the installer. On other systems, install the programs yourself and use `--no-packages`.

## Install

```sh
git clone https://github.com/Adomancer/monolit.git
cd monolit
./install.sh
```

A menu opens: pick what to install and which style to start with. **Preview** goes through the same choices and only shows what would happen. Later, `monolit` without a command opens the menu again to update, check the setup, add packages or uninstall. To skip the menu, use `--yes`, `--no-packages` or `--dry-run`.

It writes to `~/.local/share/monolit` and `~/.local/bin/monolit`, and adds one line to `hyprland.lua` after making a backup. If you have no Hyprland config, or only the example Hyprland writes by itself, which is then backed up, it writes a small one with your keyboard layout and the keys below, and turns on these in the menu: kitty, Firefox (the default browser), the file manager [Ski](https://github.com/ilyamiro/Ski), Loupe, mpv and Papers to open files, fonts, and the sound, network, Bluetooth and battery services the panels need. If you already have a config, they are in the menu but off. Ski is not a package: one checked release is copied into `/usr/local`, and neither `dnf`, `pacman` nor `monolit update` updates it. An old `hyprland.conf` is never touched: the installer stops and tells you.

On a fresh Fedora Workstation that is all you need: log out, then choose Hyprland with the gear on the login screen. On Arch and minimal Fedora, restart once so that Bluetooth and the network service start. The installer leaves NetworkManager off if another network program is in use, and it does not install a login screen; without one, run `start-hyprland` from a text console.

Put wallpapers in `~/Pictures/Wallpapers`. For NVIDIA cards, read [Hyprland's notes](https://wiki.hypr.land/nvidia/) first; the installer does not install drivers.

If you already use Hyprland, turn off your current bar, launcher and notification program yourself, then run `monolit doctor`: it also reports keys that are bound twice.

**Updates** in Settings, or `monolit update`, moves to the newest release, `monolit rollback` goes back, and `monolit uninstall` removes it.

## Keys

| Key | Opens |
|---|---|
| `SUPER+Tab` | Every workspace: arrows and `Enter`, `Shift` + arrows moves a window, or drag it |
| `SUPER+D` / `C` / `W` | Launcher / clipboard / wallpaper |
| `SUPER+B` / `N` / `V` / `S` / `M` | System / network / audio / today / music |
| `SUPER+U` | Screen time |
| `CTRL+ALT+P` / `SUPER+L` | Power / lock |
| `Print` / `SHIFT+Print` / `SUPER+Print` | Screenshot / copy text / record |
| `SUPER+SHIFT+Print` | Screenshot, then draw on it in Satty |
| `SUPER+SHIFT+E` / `SUPER+H` | Widget editor / settings |
| `SUPER+/` | All shortcuts, with search |
| `SUPER+SHIFT+S` | Next style |
| `SUPER+A` / `SUPER+R` | Hide the bar / restart the shell |

The config the installer writes for a new Hyprland adds these:

| Key | Does |
|---|---|
| `SUPER+Return` / `SUPER+F` / `SUPER+E` | Terminal (kitty) / browser (Firefox) / files (Ski) |
| `SUPER+Q` / `SUPER+ALT+F` / `SUPER+SHIFT+F` | Close / maximize / float the window |
| `SUPER+arrows` | Move the focus; with `CTRL` move the window, with `SHIFT` resize it |
| `SUPER+1`…`0` | Go to a workspace; with `SHIFT`, take the window along |
| `SUPER+Space` | Play or pause |
| `SUPER+SHIFT+Q` | Leave Hyprland |

Put your own `hl.*` lines after Monolit's line in `hyprland.lua` to change them. Give them a `description` and the list on `SUPER+/` shows it: `hl.bind("SUPER + T", hl.dsp.exec_cmd("thunderbird"), { description = "Mail" })`. `monolit help` lists every command.

## Files and network

- Settings: `~/.config/monolit/config.json`. Widget layouts: `layout.json` next to it. A broken file is reported and never overwritten.
- Window options in Settings are sent to Hyprland only once you change them; until then your own `hyprland.lua` decides.
- Monitor settings you keep go to `monitors.json` in the same folder and are sent to Hyprland at start; without that file your own config decides.
- Weather asks open-meteo.com about the city you enter; without a city it asks nothing.
- Lyrics send the title and artist to lrclib.net, and to NetEase (music.163.com) for the time of each word. You can turn off either in Settings. Spelling them in Latin letters happens on your computer, with `mecab` and `uconv`.
- Notifications you have not dismissed are kept for a week in `~/.local/state/monolit/notifications.json`, which only you can read. You can turn this off in Settings.
- Opening Settings asks GitHub for the names of Monolit's releases, at most every six hours. A newer one gets an **Update** button there; nothing is installed without a click.
- Screen time keeps app names and durations in `~/.local/state/monolit/usage.json`, never window titles, and sends nothing. You can turn it off or clear it in Settings.
- `monolit apps on` gives kitty, Ski, GTK and Qt programs Monolit's colours, which follow the wallpaper and the light or dark mode. It backs up every file it changes, and `monolit apps off` puts everything back.
  - kitty, Ski and Qt programs change while they are open. GTK 4 ones switch between light and dark, and take a new accent at their next start. GTK 3 ones need `adw-gtk3` and a new start for both.
  - Qt needs `qt6ct` or `qt5ct`, and one new login the first time.
- The colours are in `~/.config/monolit/colors/` for anything else that can read them. Turn off `apps.colors` to stop writing them.
- `monolit mode toggle` switches between light and dark; `monolit mode set auto` is light outside the night light's hours.

## Development

```sh
tools/check.sh                                 # everything that needs no desktop; GitHub runs it too
tests/load.sh stones dark /tmp/out             # the real shell and every panel, on a screen in memory; needs sway
node --test 'tests/*.test.mjs'                 # logic
node tools/check-tokens.mjs                    # no colours or sizes outside theme/
tests/install.sh                               # installer, in a throwaway home
WALL=a.jpg tools/nested.sh tests/overview-session.sh /tmp/out            # workspaces and the wall of wallpapers
WALL=a.jpg tools/nested.sh tests/overview-live-session.sh /tmp/out       # windows that change while the overview is open
tests/apps.sh                                  # other programs, connecting and letting go
WALL=a.jpg WALL2=b.jpg tools/nested.sh tests/apps-session.sh /tmp/out   # both following the wallpaper
WALL=a.jpg tools/nested.sh tests/colors-session.sh /tmp/out              # real GTK and Qt windows, dark and light
tests/install-menu.sh                          # its menu, with real keys in tmux
for p in panels launcher windows widgets texts lock; do tools/nested.sh tests/geometry-session.sh /tmp/out slabs $p & done; wait   # overlaps, cut text, corners
for p in window controls carved slabs stones look; do tools/nested.sh tests/settings-session.sh /tmp/out $p & done; wait   # needs WALL too
WALL=/path/to/picture.jpg tools/nested.sh tests/m5-session.sh /tmp/out   # a surface, in its own Hyprland

# the pictures on this page: stills, light, tour, overview, wall or styles
python3 tools/showcase/walls.py /tmp/walls; WALLS=/tmp/walls NESTED_TIMEOUT=100 tools/nested.sh tools/showcase/record.sh /tmp/rec tour
tools/showcase/encode.sh /tmp/rec
```

## License

Monolit is licensed under the [GNU General Public License v3.0](LICENSE). The bundled fonts keep their own licences: Sofia Sans (OFL) and Phosphor (MIT), see `assets/fonts`.
