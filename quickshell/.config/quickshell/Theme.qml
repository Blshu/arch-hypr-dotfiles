pragma Singleton
import QtQuick

QtObject {
    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property color bg: "#1b1b21"
    readonly property color border: "#46464f"

    readonly property color wsBg: "#2a292f"
    readonly property color wsActiveBg: "#c0c1ff"
    readonly property color wsHoverBg: "#e4e1e9"

    readonly property color clockFg: "#c0c1ff"
    readonly property color audioFg: "#c5c4dd"
    readonly property color batteryFg: "#e8b9d4"
    readonly property color networkFg: "#c0c1ff"
    readonly property color cpuFg: "#e8b9d4"
    readonly property color mprisFg: "#c7c5d0"
    readonly property color textMuted: "#918f9a"
    readonly property color todayRed: "#ffb4ab"
}
