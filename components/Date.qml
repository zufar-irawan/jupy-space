import QtQuick
import Quickshell

// Tanggal dalam bahasa Indonesia, contoh: KAMIS / 24 Des.
Card {
    id: root

    height: 60
    accent: theme.accent

    readonly property var localeId: Qt.locale("id_ID")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 1
        width: parent.width - 12

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.localeId.dayName(clock.date.getDay(), Locale.LongFormat).toUpperCase()
            color: root.theme.accent
            font.family: root.theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.letterSpacing: 1.2
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: clock.date.getDate() + " " + root.localeId.monthName(clock.date.getMonth(), Locale.ShortFormat)
            color: root.theme.text
            font.family: root.theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }
}
