import QtQuick
import qs.theme

// The one easing for anything that changes place or size.
NumberAnimation {
    property bool leaving: false
    duration: Motion.page
    easing.type: Easing.BezierSpline
    easing.bezierCurve: leaving ? Motion.easeIn : Motion.easeOut
}
