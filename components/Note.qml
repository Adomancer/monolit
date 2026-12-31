import QtQuick
import qs.theme

// A quiet line for empty states and errors.
Label {
    leftPadding: Metrics.l
    rightPadding: Metrics.l
    topPadding: Metrics.m
    bottomPadding: Metrics.m
    width: Metrics.panel
    wrapMode: Text.Wrap
    color: Colors.muted
}
