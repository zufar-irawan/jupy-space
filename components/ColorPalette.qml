import QtQuick

// File ini di-generate otomatis oleh matugen dari warna wallpaper.
// Jangan edit manual — ubah templates/ColorPalette.qml lalu jalankan ulang:
//   matugen image --prefer saturation --mode dark "/path/ke/wallpaper"
QtObject {
    readonly property color primary: "#aec6ff"
    readonly property color primaryForeground: "#122f60"
    readonly property color surface: "#111318"
    readonly property color surfaceContainer: "#1e1f25"
    readonly property color surfaceContainerHigh: "#282a2f"
    readonly property color surfaceForeground: "#e2e2e9"
    readonly property color surfaceForegroundVariant: "#c5c6d0"
    readonly property color outline: "#8e9099"
    readonly property color outlineVariant: "#44474f"

    // Warna status: merah dari error MD3, sisanya hue-shift dari primary
    // supaya tetap senada dengan wallpaper.
    readonly property color red: "#ffb4ab"
    readonly property color yellow: "#fff2ae"
    readonly property color green: "#aeffc2"
    readonly property color teal: "#aefff8"
    readonly property color blue: "#aec9ff"
}
