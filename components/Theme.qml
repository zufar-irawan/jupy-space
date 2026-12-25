import QtQuick

// Semua ukuran & warna bar ada di sini biar gampang diedit.
// Warna (palette) di-generate otomatis oleh matugen dari wallpaper
// ke components/ColorPalette.qml; ubah templates/ColorPalette.qml untuk memetakan warna.
QtObject {
    // Ukuran
    readonly property int barWidth: 100
    readonly property int barPadding: 10
    readonly property int cardWidth: 80
    readonly property int cardRadius: 20
    readonly property int cardSpacing: 8
    readonly property int workspaceCount: 5

    // Font
    readonly property string fontFamily: "JetBrainsMono Nerd Font"

    // Palet dinamis (mengikuti wallpaper lewat matugen)
    readonly property ColorPalette palette: ColorPalette {}

    readonly property color text: palette.surfaceForeground
    readonly property color subtext: palette.surfaceForegroundVariant
    readonly property color muted: palette.outline
    readonly property color accent: palette.primary
    readonly property color onAccent: palette.primaryForeground
    readonly property color blue: palette.blue
    readonly property color teal: palette.teal
    readonly property color green: palette.green
    readonly property color yellow: palette.yellow
    readonly property color red: palette.red
    readonly property color outline: palette.outline
    readonly property color outlineVariant: palette.outlineVariant

    // Bar (latar full height)
    readonly property color bar: Qt.rgba(palette.surface.r, palette.surface.g, palette.surface.b, 0.93)
    readonly property color barBorder: Qt.rgba(palette.outline.r, palette.outline.g, palette.outline.b, 0.35)

    // Kartu (saat ini transparan di Card.qml, disiapkan kalau mau dipakai lagi)
    readonly property color card: Qt.rgba(palette.surfaceContainer.r, palette.surfaceContainer.g, palette.surfaceContainer.b, 0.94)
    readonly property color cardHover: Qt.rgba(palette.surfaceContainerHigh.r, palette.surfaceContainerHigh.g, palette.surfaceContainerHigh.b, 0.97)
    readonly property color cardBorder: Qt.rgba(palette.outlineVariant.r, palette.outlineVariant.g, palette.outlineVariant.b, 0.7)
}
