import QtQuick
import qs.theme

// Carries the look from the config into the theme. The shell and the lock screen each have one.
Item {
    component Set: Binding { required property string key; property real per: 0; value: per ? Config.values[key] / per : Config.values[key] }
    // Before the accent, which the light mode makes deeper.
    Binding { target: Colors; property: "light"; value: Accent.light }
    Binding { target: Colors; property: "source"; value: Accent.source }
    Binding { target: Colors; property: "accent"; value: Accent.value }
    Set { target: Metrics; property: "style"; key: "style" }
    Set { target: Metrics; property: "scale"; key: "look.scale"; per: 100 }
    Set { target: Metrics; property: "roundness"; key: "look.roundness"; per: 100 }
    Set { target: Metrics; property: "barScale"; key: "bar.size"; per: 100 }
    Set { target: Colors; property: "palette"; key: "look.palette" }
    Set { target: Colors; property: "opacity"; key: "look.opacity"; per: 100 }
    Set { target: Motion; property: "speed"; key: "look.speed"; per: 100 }
    Set { target: Motion; property: "reduced"; key: "reduceMotion" }
    Set { target: Fonts; property: "ownText"; key: "look.textFont" }
    Set { target: Fonts; property: "ownDisplay"; key: "look.displayFont" }
}
