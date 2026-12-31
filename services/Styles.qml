pragma Singleton
import Quickshell
import "../logic/config.mjs" as Schema

// Which of the looks is on. The sizes and colours of each are in theme/Metrics.qml and theme/Colors.qml.
Singleton {
    readonly property list<string> names: Schema.SCHEMA["style"].of
    function next(): bool { return Config.set("style", names[(names.indexOf(Config.values["style"]) + 1) % names.length]); }
}
