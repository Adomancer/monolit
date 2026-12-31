pragma Singleton
import QtQuick
import Quickshell
import "../logic/accent.mjs" as Picker

// The accent: fixed in the config, or picked from the wallpaper.
Singleton {
    id: root
    readonly property string configured: Config.values["accent"]
    readonly property string wallpaper: Wallpapers.shown
    property string picked: Picker.FALLBACK
    readonly property string value: configured === "auto" ? picked : configured
    onWallpaperChanged: if (!wallpaper) picked = Picker.FALLBACK

    ColorQuantizer {
        source: root.configured === "auto" && root.wallpaper ? `file://${encodeURI(root.wallpaper)}` : ""
        depth: 4
        rescaleSize: 96
        onColorsChanged: if (colors.length) root.picked = Picker.pickAccent(Array.from(colors, c => c.toString()))
    }
}
