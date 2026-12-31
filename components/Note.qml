import QtQuick
import qs.theme

// A quiet line for empty states and errors.
Label {
    leftPadding: Metrics.rowInset
    rightPadding: Metrics.rowInset
    topPadding: Metrics.loose ? Metrics.m : Metrics.xs
    bottomPadding: Metrics.m
    width: Metrics.inner
    wrapMode: Text.Wrap
    color: Colors.muted
}
