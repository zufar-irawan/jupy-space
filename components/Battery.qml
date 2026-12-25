import QtQuick
import Quickshell.Services.UPower

// Baterai: ikon berubah sesuai persentase, warna berubah saat low/charging.
Card {
    id: root

    height: 64

    readonly property var device: UPower.displayDevice
    readonly property bool ready: device !== null && device.ready
    // UPower mengembalikan persentase dalam skala 0..1.
    readonly property int percent: ready ? Math.round(device.percentage * 100) : 0
    readonly property int state: ready ? device.state : UPowerDeviceState.Unknown
    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged
    readonly property bool critical: ready && percent <= 10 && !charging
    readonly property bool warning: ready && percent <= 20 && !charging

    accent: !ready ? theme.muted : charging ? theme.green : critical ? theme.red : warning ? theme.yellow : theme.green

    readonly property string icon: {
        if (!ready) return "";
        if (charging) return "";
        if (full || percent > 80) return "";
        if (percent > 60) return "";
        if (percent > 40) return "";
        if (percent > 20) return "";
        return "";
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            color: root.theme.accent
            font.family: root.theme.fontFamily
            font.pixelSize: 22
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.ready ? root.percent + "%" : "--%"
            color: root.critical || root.warning ? root.accent : root.theme.text
            font.family: root.theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }
}
