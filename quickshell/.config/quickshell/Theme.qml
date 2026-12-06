pragma Singleton
import QtQuick

QtObject {
    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property color bg: "#292929"
    readonly property color border: "#3d3d3d"

    readonly property color wsBg: "#3d3d3d"
    readonly property color wsActiveBg: "#a0a0a0"
    readonly property color wsHoverBg: "#d1d1d1"

    readonly property color clockFg: "#689eda"
    readonly property color audioFg: "#7294e1"
    readonly property color batteryFg: "#80ca7f"
    readonly property color networkFg: "#c86abf"
    readonly property color cpuFg: "#d29f70"
    readonly property color mprisFg: "#b8b8b8"
    readonly property color textMuted: "#aeb4cd"
    readonly property color todayRed: "#ff4d4d"
}