import QtQuick
import Quickshell

// Jam (format 24 jam).
Card {
    id: root

    height: 60
    accent: theme.accent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: root.theme.accent
        font.family: root.theme.fontFamily
        font.pixelSize: 22
        font.weight: Font.Bold
    }
}
