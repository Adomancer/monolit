import QtQuick
import Quickshell
import qs.services

// The wall of wallpapers. It stays a moment after it is closed, while the chosen one grows into the desktop.
Scope {
    id: root
    property bool busy: false
    LazyLoader { active: Panels.active === "wallpaper" || root.busy; WallWindow { onStarted: root.busy = true; onDone: root.busy = false } }
}
