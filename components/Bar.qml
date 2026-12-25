import QtQuick
import Quickshell

// Panel utama: bar vertikal di sisi kiri desktop, full height.
// Workspace di pojok atas; jam, tanggal, baterai, sound, wifi di pojok bawah.
PanelWindow {
    id: root

    readonly property Theme theme: Theme {}

    anchors {
        top: true
        left: true
        bottom: true
    }

    implicitWidth: theme.barWidth
    color: theme.bar
    exclusiveZone: theme.barWidth
    aboveWindows: true

    Item {
        anchors.fill: parent

        // Garis tipis di sisi kanan bar.
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: root.theme.barBorder
        }

        // Pojok atas: workspace.
        Workspaces {
            anchors.top: parent.top
            anchors.topMargin: root.theme.barPadding
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Pojok bawah: jam, tanggal, baterai, sound, wifi.
        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.theme.barPadding
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.theme.cardSpacing

            Clock {}
            Date {}

            // Garis pemisah antara grup waktu dan grup status.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 28
                height: 2
                radius: 1
                color: root.theme.barBorder
            }

            Battery {}
            Sound {}
            Wifi {}
        }
    }
}
