import QtQuick
import Quickshell
import qs.services

// Every workspace at once. It stays a moment after it is closed, to grow back into the desktop.
Scope {
    id: root
    property bool busy: false
    LazyLoader { active: Panels.active === "overview" || root.busy; OverviewWindow { onStarted: root.busy = true; onDone: root.busy = false } }
}
