//@ pragma ShellId monolit-proto-gerak
import QtQuick
import Quickshell
import "prototipe/gerak"

// SATU=1: semua dalam satu jendela. SATU=0: satu jendela per permukaan.
// TETAP=1: jendela panel tidak dilepas saat tertutup.
ShellRoot {
    id: root
    readonly property int putaran: parseInt(Quickshell.env("PUTARAN") || "4")
    readonly property bool satu: Quickshell.env("SATU") === "1"
    readonly property bool tetap: Quickshell.env("TETAP") === "1"
    readonly property bool lirik: Quickshell.env("LIRIK") !== "0"
    property int langkah: 0
    readonly property bool bukaKanan: langkah % 4 === 1
    readonly property bool bukaKiri: langkah % 4 === 3
    property var hasil: ({})

    FontLoader { source: "aset/font/SofiaSans.ttf" }
    FontLoader { source: "aset/font/SofiaSansExtraCondensed.ttf" }

    LazyLoader {
        active: root.satu
        Jendela {
            nama: "satu"
            anchors { top: true; bottom: true; left: true; right: true }
            LirikJalan { id: l1; visible: root.lirik; jalan: root.lirik; anchors.bottom: parent.bottom; Component.onCompleted: root.hasil.lirik = l1 }
            BalokIsi { id: a1; buka: root.bukaKanan; y: 40; height: parent.height - 40; anchors.right: parent.right; IsiKanan {} Component.onCompleted: root.hasil.kanan = a1 }
            BalokIsi { id: b1; kiri: true; buka: root.bukaKiri; y: 40; height: parent.height - 40; IsiKiri {} Component.onCompleted: root.hasil.kiri = b1 }
        }
    }
    LazyLoader {
        active: !root.satu
        Scope {
            Jendela {
                nama: "lirik"; visible: root.lirik
                anchors { left: true; right: true; bottom: true } implicitHeight: 480
                LirikJalan { id: l2; jalan: root.lirik; Component.onCompleted: root.hasil.lirik = l2 }
            }
            Jendela {
                nama: "kanan"; visible: root.tetap || a2.buka || a2.geser < 1
                anchors { top: true; bottom: true; right: true } margins.top: 40; implicitWidth: 480
                BalokIsi { id: a2; buka: root.bukaKanan; height: parent.height; IsiKanan {} Component.onCompleted: root.hasil.kanan = a2 }
            }
            Jendela {
                nama: "kiri"; visible: root.tetap || b2.buka || b2.geser < 1
                anchors { top: true; bottom: true; left: true } margins.top: 40; implicitWidth: 480
                BalokIsi { id: b2; kiri: true; buka: root.bukaKiri; height: parent.height; IsiKiri {} Component.onCompleted: root.hasil.kiri = b2 }
            }
        }
    }
    function laporan(nama: string, d: var): void {
        if (!d.length) return;
        const s = Array.from(d).sort((a, b) => a - b), pilih = p => s[Math.min(s.length - 1, Math.floor(s.length * p))].toFixed(2);
        console.info("UKUR", nama, "n=" + s.length, "median=" + pilih(.5), "p99=" + pilih(.99), "maks=" + pilih(1), "lewat>10.4ms=" + s.filter(v => v > 10.4).length);
    }
    Timer {
        interval: parseInt(Quickshell.env("JEDA") || "400"); repeat: true; running: true
        onTriggered: {
            if (++root.langkah < root.putaran * 4) return;
            for (const n of ["kanan", "kiri", "lirik"]) root.laporan(n, root.hasil[n].data_);
            Qt.quit();
        }
    }
}
