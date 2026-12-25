import QtQuick
import Quickshell

// Jam dua baris: HH di atas, mm di bawah.
Card {
    id: root

    height: content.implicitHeight + 2
    accent: theme.accent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        id: content
        anchors.centerIn: parent
        horizontalAlignment: Text.AlignHCenter
        text: Qt.formatDateTime(clock.date, "HH") + "\n" + Qt.formatDateTime(clock.date, "mm")
        lineHeight: 0.78
        color: root.theme.accent
        font.family: root.theme.fontFamily
        font.pixelSize: 43
        font.weight: Font.Bold
    }
}
