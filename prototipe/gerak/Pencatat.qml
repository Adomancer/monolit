import QtQuick
// Mencatat jarak antar-frame selama animasi berjalan.
FrameAnimation {
    property var data: []
    onTriggered: if (currentFrame > 1) data.push(frameTime * 1000)
}
