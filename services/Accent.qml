pragma Singleton
import QtQuick
import Quickshell
import "../logic/accent.mjs" as Picker
import "../logic/night.mjs" as Night
import "../logic/palettes.mjs" as Palettes

// The accent: fixed in the config, or picked from the wallpaper. And whether the look is light.
Singleton {
    id: root
    readonly property string configured: Config.values["accent"]
    readonly property string wallpaper: Wallpapers.shown
    property string picked: Picker.FALLBACK
    readonly property string source: configured === "auto" ? picked : configured
    readonly property string value: light ? Palettes.deepen(source) : source
    readonly property string mode: Config.values["look.mode"]
    readonly property bool light: Palettes.isLight(mode, mode === "auto" && Night.inside(clock.hours * 60 + clock.minutes, Config.values["night.from"], Config.values["night.to"]))
    SystemClock { id: clock; enabled: root.mode === "auto"; precision: SystemClock.Minutes }
    onWallpaperChanged: if (!wallpaper) picked = Picker.FALLBACK

    ColorQuantizer {
        source: root.configured === "auto" && root.wallpaper ? Paths.url(root.wallpaper) : ""
        depth: 4
        rescaleSize: 96
        onColorsChanged: if (colors.length) root.picked = Picker.pickAccent(Array.from(colors, c => c.toString()))
    }
}
