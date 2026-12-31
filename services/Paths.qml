pragma Singleton
import Quickshell

Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property string config: Quickshell.env("MONOLIT_CONFIG_DIR") || `${Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"}/monolit`
    readonly property string state: Quickshell.env("MONOLIT_STATE_DIR") || `${Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"}/monolit`
    readonly property string cache: Quickshell.env("MONOLIT_CACHE_DIR") || `${Quickshell.env("XDG_CACHE_HOME") || home + "/.cache"}/monolit`
    function expand(path: string): string { return path.replace(/^~(?=\/|$)/, home); }
    function url(path: string): string { return path ? `file://${path.split("/").map(encodeURIComponent).join("/")}` : ""; }
}
