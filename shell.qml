import Quickshell
import QtQuick

PanelWindow {
    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 40

    color: "#1e1e2e"

    Text {
        anchors.centerIn: parent

        text: "Hello, Jupiter!"
        color: "#cdd6f4"
        font.pixelSize: 16
    }
}