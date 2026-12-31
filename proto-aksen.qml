//@ pragma ShellId monolit-proto-aksen
import QtQuick
import Quickshell
import "logika/aksen.mjs" as Aksen

// Mencetak aksen tiap wallpaper di GAMBAR (dipisah baris baru), lalu keluar.
ShellRoot {
    id: root
    readonly property var daftar: Quickshell.env("GAMBAR").split("\n").filter(s => s)
    property var hasil: ({})
    Variants {
        model: root.daftar
        ColorQuantizer {
            required property string modelData
            source: "file://" + modelData
            depth: 4; rescaleSize: 96
            onColorsChanged: {
                if (!colors.length) return;
                const p = Array.from(colors, c => c.toString()), a = Aksen.pilihAksen(p);
                root.hasil[modelData] = { f: modelData, a, k: Aksen.kontras(a, Aksen.HITAM), p };
                tutup.restart();
            }
        }
    }
    Timer { id: tutup; interval: 600; onTriggered: { for (const f of root.daftar) if (root.hasil[f]) console.info("HASIL", JSON.stringify(root.hasil[f])); Qt.quit(); } }
}
