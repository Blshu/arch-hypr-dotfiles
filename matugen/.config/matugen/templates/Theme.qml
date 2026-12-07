pragma Singleton
import QtQuick

QtObject {
    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property color bg: "{{colors.surface_container_low.default.hex}}"
    readonly property color border: "{{colors.outline_variant.default.hex}}"

    readonly property color wsBg: "{{colors.surface_container_high.default.hex}}"
    readonly property color wsActiveBg: "{{colors.primary.default.hex}}"
    readonly property color wsHoverBg: "{{colors.on_surface.default.hex}}"

    readonly property color clockFg: "{{colors.primary.default.hex}}"
    readonly property color audioFg: "{{colors.secondary.default.hex}}"
    readonly property color batteryFg: "{{colors.tertiary.default.hex}}"
    readonly property color networkFg: "{{colors.primary_fixed_dim.default.hex}}"
    readonly property color cpuFg: "{{colors.tertiary_fixed_dim.default.hex}}"
    readonly property color mprisFg: "{{colors.on_surface_variant.default.hex}}"
    readonly property color textMuted: "{{colors.outline.default.hex}}"
    readonly property color todayRed: "{{colors.error.default.hex}}"
}
