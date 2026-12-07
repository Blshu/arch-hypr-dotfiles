pragma Singleton
import QtQuick

QtObject {
    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property color bg: "#201a1e"
    readonly property color border: "#4e444a"

    readonly property color wsBg: "#2f282c"
    readonly property color wsActiveBg: "#f4b2e3"
    readonly property color wsHoverBg: "#ecdfe5"

    readonly property color clockFg: "#f4b2e3"
    readonly property color audioFg: "#dbbed1"
    readonly property color batteryFg: "#f5b9a4"
    readonly property color networkFg: "#f4b2e3"
    readonly property color cpuFg: "#f5b9a4"
    readonly property color mprisFg: "#d2c2cb"
    readonly property color textMuted: "#9b8d95"
    readonly property color todayRed: "#ffb4ab"
}
