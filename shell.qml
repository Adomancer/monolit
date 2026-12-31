//@ pragma ShellId monolit
import QtQuick
import Quickshell
import qs.services
import qs.surfaces.bar
import qs.surfaces.capture
import qs.surfaces.editor
import qs.surfaces.launcher
import qs.surfaces.notifications
import qs.surfaces.osd
import qs.surfaces.panels
import qs.surfaces.polkit
import qs.surfaces.settings
import qs.surfaces.wallpaper
import qs.theme

ShellRoot {
    Binding { target: Colors; property: "accent"; value: Accent.value }
    Binding { target: Metrics; property: "style"; value: Config.values["style"] }
    Binding { target: Motion; property: "reduced"; value: Config.values["reduceMotion"] }

    // Services that must work before anything shows them.
    Component.onCompleted: { Clipboard.watch(); Guard.start(); Polkit.start(); AppColors.start(); }

    Ipc {}
    Variants { model: Quickshell.screens; Backdrop {} }
    Variants { model: Quickshell.screens; Bar {} }
    EdgePanel {
        edge: "right"
        pages: ({ system: systemPage, network: networkPage, audio: audioPage, today: todayPage, music: musicPage, power: powerPage, tray: trayPage })
        Component { id: systemPage; SystemPanel {} }
        Component { id: networkPage; NetworkPanel {} }
        Component { id: audioPage; AudioPanel {} }
        Component { id: todayPage; TodayPanel {} }
        Component { id: musicPage; MusicPanel {} }
        Component { id: powerPage; PowerPanel {} }
        Component { id: trayPage; TrayMenu {} }
    }
    EdgePanel {
        edge: "left"
        pages: ({ launcher: launcherPage, clipboard: clipboardPage })
        Component { id: launcherPage; Launcher {} }
        Component { id: clipboardPage; ClipboardList {} }
    }
    EdgePanel {
        edge: "bottom"
        thickness: Metrics.strip
        pages: ({ wallpaper: wallpaperPage })
        Component { id: wallpaperPage; Picker {} }
    }
    LazyLoader { active: Editor.active; EditorWindow {} }
    LazyLoader { active: Polkit.active; PolkitDialog {} }
    LazyLoader { active: Settings.active; SettingsWindow {} }
    LazyLoader { active: Capture.active; CaptureWindow {} }
    Popups {}
    OsdWindow {}
}
