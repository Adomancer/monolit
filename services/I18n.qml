pragma Singleton
import QtQuick
import Quickshell
import "../i18n/en.mjs" as En
import "../i18n/id.mjs" as Id

Singleton {
    readonly property var table: Config.values["language"] === "id" ? Id.default : En.default
    readonly property var locale: Qt.locale(Config.values["language"] === "id" ? "id_ID" : "en_GB")
    // A clock format may name the day or the month, so it follows the language too.
    function time(date: date, format: string): string { return locale.toString(date, format); }
    function has(key: string): bool { return key in table; }
    function t(key: string, arg: var): string {
        const text = table[key] ?? key;
        return arg === undefined ? text : text.replace("%1", arg);
    }
}
