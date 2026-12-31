pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../logic/status.mjs" as Status

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool ready: sink?.ready ?? false
    readonly property int percent: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property var devices: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)
    readonly property var outputs: devices.filter(n => n.isSink)
    readonly property var inputs: devices.filter(n => !n.isSink)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)
    function deviceName(n: PwNode): string { return n?.nickname || n?.description || n?.name || ""; }
    function appName(n: PwNode): string { return n?.properties["application.name"] || deviceName(n); }
    function useOutput(n: PwNode): void { Pipewire.preferredDefaultAudioSink = n; }
    function useInput(n: PwNode): void { Pipewire.preferredDefaultAudioSource = n; }
    readonly property string icon: Status.volumeIcon(percent, muted)

    // Only for a change on the same device, so switching outputs or starting up stays silent.
    signal volumeTouched
    signal micTouched

    function setPercent(p: int): void {
        if (!ready) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(Config.values["audio.max"], p)) / 100;
    }
    function nudge(steps: int): void {
        const before = percent, was = muted;
        setPercent(percent + steps * Config.values["audio.step"]);
        if (ready && percent === before && muted === was) volumeTouched(); // at the end of the range
    }
    function toggleMute(): void { if (ready) sink.audio.muted = !sink.audio.muted; }
    function toggleMic(): void { if (source?.ready) source.audio.muted = !source.audio.muted; }

    PwObjectTracker { objects: [root.sink, root.source, ...root.tracked].filter(n => n) }

    property var tracked: []         // extra nodes someone is showing
    property string sinkSeen
    property string sourceSeen
    readonly property string sinkState: ready ? `${sink.id}|${percent}|${muted}` : ""
    readonly property string sourceState: source?.ready ? `${source.id}|${micMuted}` : ""
    onSinkStateChanged: {
        const same = sinkSeen && sinkState && sinkSeen.split("|")[0] === sinkState.split("|")[0];
        sinkSeen = sinkState;
        if (same && !settling.running) volumeTouched();
    }
    onSourceStateChanged: {
        const same = sourceSeen && sourceState && sourceSeen.split("|")[0] === sourceState.split("|")[0];
        sourceSeen = sourceState;
        if (same && !settling.running) micTouched();
    }
    Timer { id: settling; interval: 1000; running: true }
}
