import QtQuick

// File ini di-generate otomatis oleh matugen dari warna wallpaper.
// Jangan edit manual — ubah templates/ColorPalette.qml lalu jalankan ulang:
//   matugen image --prefer saturation --mode dark "/path/ke/wallpaper"
QtObject {
    readonly property color primary: "{{ colors.primary.default.hex }}"
    readonly property color primaryForeground: "{{ colors.on_primary.default.hex }}"
    readonly property color surface: "{{ colors.surface.default.hex }}"
    readonly property color surfaceContainer: "{{ colors.surface_container.default.hex }}"
    readonly property color surfaceContainerHigh: "{{ colors.surface_container_high.default.hex }}"
    readonly property color surfaceForeground: "{{ colors.on_surface.default.hex }}"
    readonly property color surfaceForegroundVariant: "{{ colors.on_surface_variant.default.hex }}"
    readonly property color outline: "{{ colors.outline.default.hex }}"
    readonly property color outlineVariant: "{{ colors.outline_variant.default.hex }}"

    // Warna status: merah dari error MD3, sisanya hue-shift dari primary
    // supaya tetap senada dengan wallpaper.
    readonly property color red: "{{ colors.error.default.hex }}"
    readonly property color yellow: "{{ colors.primary.default.hex | set_hue: 50 }}"
    readonly property color green: "{{ colors.primary.default.hex | set_hue: 135 }}"
    readonly property color teal: "{{ colors.primary.default.hex | set_hue: 175 }}"
    readonly property color blue: "{{ colors.primary.default.hex | set_hue: 220 }}"
}
