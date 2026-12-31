//@ pragma ShellId monolit-proto-lock
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import "prototipe/gerak"

// Hanya untuk Hyprland uji. PAM=terima|tolak memakai konfigurasi palsu di prototipe/pam.
ShellRoot {
    id: root
    readonly property double mulai: parseFloat(Quickshell.env("MULAI")) || Date.now()
    FontLoader { source: "aset/font/SofiaSans.ttf" }
    FontLoader { source: "aset/font/SofiaSansExtraCondensed.ttf" }
    WlSessionLock {
        id: kunci
        locked: true
        onSecureChanged: {
            console.info("LOCK secure=" + secure, "ms=" + (Date.now() - root.mulai));
            if (secure) coba.start();
        }
        WlSessionLockSurface {
            color: "#0b0b12"
            Text { x: 22; anchors.bottom: parent.bottom; text: Qt.formatTime(new Date(), "HH:mm"); color: "#f4f1f3"; renderType: Text.NativeRendering; font { family: "Sofia Sans Extra Condensed"; variableAxes: ({ "wght": 900 }); pixelSize: parent.height * 0.86 } }
            Rectangle { anchors.right: parent.right; width: 560; height: 84; color: "#f4f1f3" }
        }
    }
    Timer { id: coba; interval: 1500; onTriggered: pam.start() }
    PamContext {
        id: pam
        configDirectory: "prototipe/pam"
        config: Quickshell.env("PAM") || "tolak"
        onResponseRequiredChanged: if (responseRequired) respond("x")
        onCompleted: hasil => {
            console.info("LOCK pam=" + PamResult.toString(hasil));
            if (hasil !== PamResult.Success) return;
            kunci.locked = false;
            Qt.callLater(Qt.quit);
        }
    }
}
