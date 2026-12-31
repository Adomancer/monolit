//@ pragma ShellId monolit-lock
import QtQuick
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.surfaces.lock

// The lock screen, in its own process: if the shell dies, the screen stays locked, and the other way round.
// This file uses nothing from the rest of Monolit. The picture and widgets load on top of it; if they fail, a plain field remains.
ShellRoot {
    id: root
    property string password: ""
    property bool failed: false
    property string notice: ""
    readonly property int typed: password.length
    readonly property bool busy: pam.active

    function type(text: string): void { if (busy) return; failed = false; notice = ""; if (typed < 512) password += text; }
    function erase(all: bool): void { if (busy) return; failed = false; password = all ? "" : password.slice(0, -1); }
    function submit(): void {
        if (busy || !typed) return;
        notice = "";
        if (!pam.start()) { password = ""; failed = true; notice = "PAM"; }
    }

    PamContext {
        id: pam
        config: "login"
        onResponseRequiredChanged: if (responseRequired) respond(root.password)
        // Messages such as "account locked for 10 minutes" come from PAM itself.
        onPamMessage: if (messageIsError || !responseRequired) root.notice = message
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) { lock.locked = false; Qt.callLater(Qt.quit); }
            else root.failed = true;
        }
    }
    WlSessionLock {
        id: lock
        locked: true
        WlSessionLockSurface {
            id: surface
            color: "#0b0b12"
            Item {
                anchors.fill: parent
                focus: true
                Component.onCompleted: forceActiveFocus()
                Keys.onPressed: event => {
                    event.accepted = true;
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.submit();
                    else if (event.key === Qt.Key_Backspace) root.erase(event.modifiers & Qt.ControlModifier);
                    else if (event.key === Qt.Key_Escape) root.erase(true);
                    else if (event.text && event.text >= " " && event.text !== "\x7f" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier))) root.type(event.text);
                }
                Loader {
                    id: rich
                    anchors.fill: parent
                    Component.onCompleted: setSource("surfaces/lock/LockContent.qml", { session: root })
                }
                Rectangle {
                    visible: rich.status !== Loader.Ready
                    anchors.centerIn: parent
                    width: 480; height: 80
                    color: root.failed ? "#ff4d4d" : "#f4f1f3"
                    Text { anchors { left: parent.left; leftMargin: 24; verticalCenter: parent.verticalCenter } text: "■".repeat(Math.min(20, root.typed)) || root.notice || "Monolit"; color: "#0b0b12"; font.pixelSize: 24 }
                }
            }
        }
    }
}
