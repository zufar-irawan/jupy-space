import QtQuick
import Quickshell

// Panel utama: bar vertikal ramping di sisi kiri desktop, full height.
// Workspace di pojok atas; grup status (baterai, sound, wifi) lalu tanggal
// dan jam di pojok bawah.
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

        // Pojok bawah: baterai & sound (miring 90°), wifi, lalu tanggal & jam.
        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.theme.barPadding
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            spacing: root.theme.cardSpacing

            // Grup baterai & sound dengan jarak antar-widget 15px.
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 15

                Battery {
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Sound {
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }

            Wifi {
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // Garis pemisah antara grup status dan grup waktu.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 20
                height: 1
                radius: 1
                color: root.theme.barBorder
            }

            Date {
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Clock {
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
