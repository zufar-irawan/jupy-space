import QtQuick

// Kotak dasar untuk semua komponen bar.
Rectangle {
    id: root

    property Theme theme: Theme {}
    property color accent: theme.accent
    readonly property bool hovered: hover.hovered

    width: theme.cardWidth
    color: "transparent"
    border.width: 0

    HoverHandler {
        id: hover
    }
}
