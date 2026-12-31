pragma Singleton
import Quickshell
import "../i18n/en.mjs" as En
import "../i18n/id.mjs" as Id

Singleton {
    readonly property var table: Config.values["language"] === "id" ? Id.default : En.default
    function t(key: string): string { return table[key] ?? key; }
}
