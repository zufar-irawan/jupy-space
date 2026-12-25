import QtQuick

// File ini di-generate otomatis oleh matugen dari warna wallpaper.
// Jangan edit manual — ubah templates/ColorPalette.qml lalu jalankan ulang:
//   matugen image --prefer saturation --mode dark "/path/ke/wallpaper"
QtObject {
    readonly property color primary: "#eac16c"
    readonly property color primaryForeground: "#402d00"
    readonly property color surface: "#17130b"
    readonly property color surfaceContainer: "#241f17"
    readonly property color surfaceContainerHigh: "#2e2921"
    readonly property color surfaceForeground: "#ebe1d4"
    readonly property color surfaceForegroundVariant: "#d1c5b4"
    readonly property color outline: "#998f80"
    readonly property color outlineVariant: "#4d4639"

    // Warna status: merah dari error MD3, sisanya hue-shift dari primary
    // supaya tetap senada dengan wallpaper.
    readonly property color red: "#ffb4ab"
    readonly property color yellow: "#ead56c"
    readonly property color green: "#6cea8c"
    readonly property color teal: "#6ceae0"
    readonly property color blue: "#6c96ea"
}
